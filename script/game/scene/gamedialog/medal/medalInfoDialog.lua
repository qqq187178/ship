--指挥官勋章详情面板
medalInfoDialog=commonDialog:new()

function medalInfoDialog:new(medalId)
    local nc={
    	medalId=medalId,--勋章ID
        suitCfgForShow=nil,--当前勋章对应的套装配置，显示使用
	}
    setmetatable(nc,self)
    self.__index=self
    self.upgradeItem = nil
    self.medalIcon = nil
    self.strongLb = nil
    self.suitSpace=5--套装名字和描述之间的间隔
    return nc
end

function medalInfoDialog:doUserHandler()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight-105))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,20)) 
    if self.medalId == nil or self.medalId == 0 then
        do return end
    end

    local medalVo = medalVoApi:getMedalVoById(self.medalId)
    if medalVo == nil then
        do return end
    end
    local isPosed = medalVo:checkIfPosed()

    --卸下
    local function takeOffHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        medalVoApi:takeOffMedal(self.medalId)
    end
    local takeOffItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",takeOffHandler,nil,getlocal("accessory_unware"),G_t8)
    takeOffItem:setScale(0.8)
    local takeOffMenu=CCMenu:createWithItem(takeOffItem)
    takeOffMenu:setPosition(ccp(G_VisibleSizeWidth * 0.15 ,60))
    takeOffMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(takeOffMenu)
    if isPosed == false then
        takeOffItem:setEnabled(false)
    end


    --分解
    local function deComposeHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        medalVoApi:showMedalDecomposeSmallDialog(self.medalId,self.layerNum+1)
    end
    local deComposeItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",deComposeHandler,nil,getlocal("decompose"),G_t8)
    deComposeItem:setScale(0.8)
    local deComposeMenu=CCMenu:createWithItem(deComposeItem)
    deComposeMenu:setPosition(ccp(G_VisibleSizeWidth * 0.38,60))
    deComposeMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(deComposeMenu)


    --强化or突破
    local upgradeStr
    local btnEnabled = true
    if medalVo:checkIfToTopLvAndRank() == true then
        upgradeStr = getlocal("alliance_lvmax")
        btnEnabled = false
    elseif medalVo:checkIfCanEvolution() == true then
        upgradeStr = getlocal("breakthrough")
    else 
        upgradeStr = getlocal("upgrade")
    end
    local function upgradeHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local medalVoNow = medalVoApi:getMedalVoById(self.medalId)
        if medalVoNow == nil then
            do return end
        end
        if medalVoNow:checkIfToTopLvAndRank() == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_lvmax"),30)
        else
            medalVoApi:showMedalUpgradeSmallDialog(self.medalId,self.layerNum+1)
        end        
    end
    self.upgradeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",upgradeHandler,nil,upgradeStr,G_t8,11)
    self.upgradeItem:setScale(0.8)
    local upgradeMenu=CCMenu:createWithItem(self.upgradeItem)
    upgradeMenu:setPosition(ccp(G_VisibleSizeWidth * 0.62,60))
    upgradeMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(upgradeMenu)
    self.upgradeItem:setEnabled(btnEnabled)

    local setStr
    if isPosed == true then--在阵上
        setStr = getlocal("hero_honor_change")
    else
        setStr = getlocal("accessory_ware")
    end
    --替换or装配
    local function setHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick) 
        local medalVoNow = medalVoApi:getMedalVoById(self.medalId)
        if medalVoNow == nil then
            do return end
        end
        local pos = medalVoNow:getCfgPos()
        if pos then
            if medalVoNow:checkIfPosed() == true then--在阵上
                medalVoApi:showMedalPosDialog(pos,self.layerNum+1)
            else
                medalVoApi:wearMedal(self.medalId)
            end
        end
    end
    local setItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",setHandler,nil,setStr,G_t8)
    setItem:setScale(0.8)
    local setMenu=CCMenu:createWithItem(setItem)
    setMenu:setPosition(ccp(G_VisibleSizeWidth * 0.85,60))
    setMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(setMenu) 
end
--设置对话框里的tableView
function medalInfoDialog:initTableView()
    if self.medalId == nil or self.medalId == 0 then
        do return end
    end

    local medalVo = medalVoApi:getMedalVoById(self.medalId)
    if medalVo == nil then
        do return end
    end

    local posY = G_VisibleSizeHeight-84

    -- ship 背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local upBg = CCSprite:create("public/medal/medalBigBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    upBg:setAnchorPoint(ccp(0.5,1))
    upBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(upBg)

    local iconAdd,attAdd,attSpace,suitBoxSpace = 150,270,50,40
    self.suitSpace = 5
    if(G_isIphone5() == true or G_isIphoneX() == true)then
        iconAdd = 130
        attAdd = 250
        attSpace =  60
        self.suitSpace = 10
        suitBoxSpace = 50
    end

    local iconY = posY - upBg:getContentSize().height/2 + iconAdd
    
    self.medalIcon = medalVoApi:getMedalIcon(self.medalId,nil,true)
    self.medalIcon:setAnchorPoint(ccp(0.5,0.5))
    self.medalIcon:setPosition(ccp(G_VisibleSizeWidth/2,iconY))
    self.bgLayer:addChild(self.medalIcon)

    local medalName = medalVoApi:getMedalName(self.medalId)
    local nameLb = GetTTFLabel(medalName,G_t5)
    nameLb:setAnchorPoint(ccp(0.5,0.5))
    nameLb:setPosition(ccp(G_VisibleSizeWidth/2,iconY + self.medalIcon:getContentSize().height/2 + nameLb:getContentSize().height/2 + 10))
    self.bgLayer:addChild(nameLb)

    if medalVo:checkIfPosed() == true then
        local posedLb = GetTTFLabel("("..getlocal("skill_equiped")..")",G_t13)
        posedLb:setAnchorPoint(ccp(0,0.5))
        posedLb:setPosition(ccp(nameLb:getPositionX() + nameLb:getContentSize().width/2 + 5,nameLb:getPositionY()))
        self.bgLayer:addChild(posedLb)
    end
    
    local downY = iconY - self.medalIcon:getContentSize().height/2 - 5
    local posCfg = medalVo:getCfgPos()
    if posCfg then
        local posIcon = CCSprite:createWithSpriteFrameName("medal_pos_"..posCfg..".png")
        posIcon:setAnchorPoint(ccp(0.5,1))
        posIcon:setPosition(ccp(G_VisibleSizeWidth/2,downY))
        self.bgLayer:addChild(posIcon)

        downY = downY - posIcon:getContentSize().height - 5
    end

    local fightBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    fightBg:setAnchorPoint(ccp(0.5,1))
    fightBg:setPosition(G_VisibleSizeWidth/2,downY)
    self.bgLayer:addChild(fightBg)

    -- 强度
    self.strongLb = GetTTFLabel(getlocal("medal_strong")..":"..medalVo:getStrong(),G_t5)
    self.strongLb:setAnchorPoint(ccp(0.5,0.5))
    self.strongLb:setPosition(fightBg:getContentSize().width/2,fightBg:getContentSize().height/2+5)
    fightBg:addChild(self.strongLb)

    posY = posY - upBg:getContentSize().height + attAdd

    local attBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")

    -- 属性加成 背景
    self.attContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),function()end)
    self.attContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,attBg:getContentSize().height+attSpace*3+10))
    self.attContentBg:setAnchorPoint(ccp(0.5,1))
    self.attContentBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(self.attContentBg)
    
    attBg:setAnchorPoint(ccp(0.5,1))
    attBg:setPosition(self.attContentBg:getContentSize().width/2,self.attContentBg:getContentSize().height)
    self.attContentBg:addChild(attBg)

    -- 属性加成
    local attLb = GetTTFLabel(getlocal("allianceDomain_main_add"),G_t11)
    attLb:setAnchorPoint(ccp(0.5,0.5))
    attLb:setPosition(attBg:getContentSize().width/2,attBg:getContentSize().height/2+5)
    attBg:addChild(attLb)

    local attTb = medalVo:getAtt()
    local iconSize = 45
    local attX,attY = 40,self.attContentBg:getContentSize().height - attBg:getContentSize().height-attSpace/2
    for i=1,SizeOfTable(attTb) do
        local attrStr,pic = medalVoApi:getAttrByType(i)
        local value = 0
        if attTb and attTb[i] then
            value=attTb[i] * 100
        end

        local sp=CCSprite:createWithSpriteFrameName(pic)
        local iconScale=iconSize/sp:getContentSize().width
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(attX,attY)
        self.attContentBg:addChild(sp)
        sp:setScale(iconScale)

        local lb=GetTTFLabelWrap(attrStr..":",G_getLS(22,16),CCSizeMake(110,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0,0.5))
        lb:setPosition(ccp(attX+iconSize/2+5,attY))
        self.attContentBg:addChild(lb)

        local valuelb=GetTTFLabel(value > 0 and ("+"..string.format("%.2f",value).."%") or tostring(value),20)
        valuelb:setAnchorPoint(ccp(0,0.5))
        valuelb:setPosition(ccp(lb:getPositionX()+115,attY))
        valuelb:setTag(i)
        self.attContentBg:addChild(valuelb)
        if value == 0 then
            valuelb:setColor(G_ColorWhite)
        else
            valuelb:setColor(G_ownedColor)
        end

        if i % 2 == 0 then
            attX = 40
            attY = attY - attSpace
        else
            attX = G_VisibleSizeWidth/2
        end
    end


    posY = posY - self.attContentBg:getContentSize().height - 5

    -- 套装 背景
    local suitContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),function()end)
    suitContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,posY-100))
    suitContentBg:setAnchorPoint(ccp(0.5,1))
    suitContentBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(suitContentBg)

    local attTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    attTitleBg:setAnchorPoint(ccp(0.5,1))
    attTitleBg:setPosition(suitContentBg:getContentSize().width/2,suitContentBg:getContentSize().height)
    suitContentBg:addChild(attTitleBg)

    -- 套装属性
    local attTitleLb = GetTTFLabel(getlocal("medal_suit_att"),G_t11)
    attTitleLb:setAnchorPoint(ccp(0.5,0.5))
    attTitleLb:setPosition(attTitleBg:getContentSize().width/2,attTitleBg:getContentSize().height/2+5)
    attTitleBg:addChild(attTitleLb)

    local suitType = medalVo:getCfgSuitType()
    if suitType then
        local suitCfg = medalVoApi:getMedalSuitCfgByType(suitType)
        local tvY = suitContentBg:getContentSize().height-attTitleBg:getContentSize().height
        local boxX = (suitContentBg:getContentSize().width - 6 * 100)/2 + 50
        for i=1,6 do
            local cfgMedalId = suitCfg.matchMetal[i]
            local isPosed = false--该位置当前已装配同套装勋章
            local posedMedalId = medalVoApi:getMedalIDByPos(i)--当前位置上装配的勋章ID
            if posedMedalId then
                local posedMedalVo = medalVoApi:getMedalVoById(posedMedalId)
                if posedMedalVo and posedMedalVo:getCfgId() == cfgMedalId then
                    isPosed = true
                end
            end

            local mIcon = medalVoApi:getMedalCfgIcon(cfgMedalId)
            mIcon:setScale(0.8)
            mIcon:setAnchorPoint(ccp(0.5,0.5))
            mIcon:setPosition(boxX,tvY - suitBoxSpace)
            suitContentBg:addChild(mIcon)
            
            if isPosed == false then
                local graySp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
                graySp:setContentSize(mIcon:getContentSize())
                graySp:setAnchorPoint(ccp(0.5,0.5))
                graySp:setPosition(getCenterPoint(mIcon))
                mIcon:addChild(graySp)
            end
            boxX = boxX + 100
        end
        tvY = tvY - suitBoxSpace*2 - 5
        -- 套装tv
        self.suitCfgForShow = {}
        local suitData = medalVoApi:getSuit()
        for k,v in pairs(suitCfg.include) do
            local isWorked = false--当前套装是否生效
            for kk,vv in pairs(suitData) do
                if vv and vv[1] == suitType and vv[2] == v then
                    isWorked = true
                    do break end
                end
            end
            self.suitCfgForShow[k] = {suitType,v,isWorked}
        end
        self.tvWidth = suitContentBg:getContentSize().width
        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(suitContentBg:getContentSize().width,tvY-5),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setPosition(ccp(0,5))
        suitContentBg:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(80)
    else
        local noSuitLb = GetTTFLabelWrap(getlocal("medal_suit_noTip2"),G_t5,CCSizeMake(suitContentBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noSuitLb:setAnchorPoint(ccp(0.5,0.5))
        noSuitLb:setPosition(ccp(suitContentBg:getContentSize().width/2,(suitContentBg:getContentSize().height-50)/2))
        suitContentBg:addChild(noSuitLb)
    end
end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function medalInfoDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.suitCfgForShow then
            return SizeOfTable(self.suitCfgForShow)
        end
        return 0 
    elseif fn=="tableCellSizeForIndex" then
        local tvHeight
        if self.suitLbTb and self.suitLbTb[idx+1] then
            tvHeight = self.suitLbTb[idx+1][3]
        else
            tvHeight = self:getSuitCellHeight(idx+1)
        end
        return  CCSizeMake(self.tvWidth,tvHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.suitLbTb and self.suitCfgForShow then
            local lbData = self.suitLbTb[idx+1]
            local suit = self.suitCfgForShow[idx+1]
            local nameLb = lbData[1]
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(ccp(10,lbData[3]))
            cell:addChild(nameLb)

            local descLb = lbData[2]
            descLb:setAnchorPoint(ccp(0,0))
            descLb:setPosition(ccp(20,self.suitSpace))
            cell:addChild(descLb)
            if suit and suit[3] == false then
                descLb:setColor(G_ColorWhite)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function medalInfoDialog:getSuitCellHeight(cellIndex)
    local cellH = 0
    local suit = self.suitCfgForShow[cellIndex]
    if suit then
        local nameStr = medalVoApi:getMedalSuitName(suit[1],suit[2])
        local nameLb=GetTTFLabelWrap(nameStr,G_t4,CCSizeMake(self.tvWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

        local descStr = medalVoApi:getMedalSuitDesc(suit[2])
        local descLb=GetTTFLabelWrap(descStr,G_t13,CCSizeMake(self.tvWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        
        cellH = nameLb:getContentSize().height + descLb:getContentSize().height + self.suitSpace*2
        if self.suitLbTb == nil then
            self.suitLbTb = {}
        end
        self.suitLbTb[cellIndex] = {nameLb,descLb,cellH}
    end
    return cellH
end

function medalInfoDialog:update()
    if self.medalId == nil or self.medalId == 0 then
        do return end
    end
    local medalVo = medalVoApi:getMedalVoById(self.medalId)
    if medalVo == nil then
        do return end
    end

    if self.medalIcon then
        local posx,posy = self.medalIcon:getPosition()

        self.medalIcon:removeFromParentAndCleanup(true)
        self.medalIcon = nil
        
        self.medalIcon = medalVoApi:getMedalIcon(self.medalId,nil,true)
        self.medalIcon:setAnchorPoint(ccp(0.5,0.5))
        self.medalIcon:setPosition(posx,posy)
        self.bgLayer:addChild(self.medalIcon)
    end
    if self.strongLb then
        self.strongLb:setString(getlocal("medal_strong")..":"..medalVo:getStrong())
    end
    --刷新加成属性
    if self and self.attContentBg then
        local attTb = medalVo:getAtt()
        for i=1,SizeOfTable(attTb) do
            local value = 0
            if attTb and attTb[i] then
                value=attTb[i] * 100
            end
            local lb = tolua.cast(self.attContentBg:getChildByTag(i),"CCLabelTTF")
            if lb then
                local lbStr = tostring(value)
                if value > 0 then
                    lbStr = "+"..string.format("%.2f",value).."%"
                end
                lb:setString(lbStr)
                if value == 0 then
                    lb:setColor(G_ColorWhite)
                else
                    lb:setColor(G_ownedColor)
                end
            end
        end
    end

    --刷新套装属性
    if self.suitCfgForShow then
        local suitData = medalVoApi:getSuit()
        for k,v in pairs(self.suitCfgForShow) do
            local isWorked = false--当前套装是否生效
            for kk,vv in pairs(suitData) do
                if vv and vv[1] == v[1] and vv[2] == v[2] then
                    isWorked = true
                    do break end
                end
            end
            self.suitCfgForShow[k][3] = isWorked
        end
    end
    
    if self.upgradeItem then
        local upgradeStr
        local btnEnabled = true
        if medalVo:checkIfToTopLvAndRank() == true then
            upgradeStr = getlocal("alliance_lvmax")
            btnEnabled = false
        elseif medalVo:checkIfCanEvolution() == true then
            upgradeStr = getlocal("breakthrough")
        else 
            upgradeStr = getlocal("upgrade")
        end
        local btnLb = tolua.cast(self.upgradeItem:getChildByTag(11), "CCLabelTTF")
        if btnLb then
            btnLb:setString(upgradeStr)
        end
        self.upgradeItem:setEnabled(btnEnabled)
    end

    self.suitLbTb = {}
    if self.tv then
        self.tv:reloadData()
    end
end


function medalInfoDialog:tick()
    
end

function medalInfoDialog:dispose()
    self.medalId = nil
    self.suitCfgForShow = nil
    self.upgradeItem = nil
    self.medalIcon = nil
    self.strongLb = nil
    self.suitSpace = nil
end




