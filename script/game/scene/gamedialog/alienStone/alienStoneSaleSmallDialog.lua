-- 异星宝石分解面板
alienStoneSaleSmallDialog=smallDialog:new()

function alienStoneSaleSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight=G_VisibleSizeHeight-450
    nc.dialogWidth=G_VisibleSizeWidth-40

    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    return nc
end

function alienStoneSaleSmallDialog:init(layerNum,closeCallBack)
	self.layerNum=layerNum
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function closeHandler()
        self:close()
        if closeCallBack then
            closeCallBack()
        end
    end

    local function close()
		PlayEffect(audioCfg.mouseClick)
        closeHandler()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setScale(1.1)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    closeBtnItem:setPosition(ccp(self.dialogWidth-2,self.dialogHeight+5))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
	self.closeBtn:setPosition(0,0)
	dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("aw_stone_sale"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local selectBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-240))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5,1))
    selectBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-70))
    dialogBg:addChild(selectBg)

    local stoneTabIdx = 0
    -- 所有宝石
    local allStoneTb = {}
    -- 所有宝石的tableview
    local allStoneTv = nil
    -- 选中哪个宝石的index
    local showStoneIdx = 1
    -- 选中的宝石精灵
    local selectStoneSp = nil
    -- 已经选择的数量table
    local hasSelectNumTb = {}
    -- 滑动条的y坐标
    local endPosY = selectBg:getPositionY()-selectBg:getContentSize().height-50

    local effectBg = LuaCCScale9Sprite:createWithSpriteFrameName("alien_stone_effect_label_bg.png",CCRect(45,25,5,5),function()end)
    effectBg:setAnchorPoint(ccp(0.5,0.5))
    effectBg:setPosition(self.dialogWidth/2-180,endPosY)
    dialogBg:addChild(effectBg)

    local selectNumLb = GetTTFLabelWrap(0,22,CCSizeMake(effectBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    selectNumLb:setPosition(getCenterPoint(effectBg))
    effectBg:addChild(selectNumLb)

    local function refreshNum(count)
        if hasSelectNumTb[stoneTabIdx]==nil or hasSelectNumTb[stoneTabIdx][showStoneIdx]==nil then
            -- hasSelectNumTb[stoneTabIdx] = {}
            do return end
        end
        hasSelectNumTb[stoneTabIdx][showStoneIdx] = count
        if selectNumLb then
            selectNumLb:setString(count)
        end
        if selectStoneSp then
            local leftNumLb = tolua.cast(selectStoneSp:getChildByTag(12),"CCLabelTTF")
            if leftNumLb and leftNumLb.setString and allStoneTb[stoneTabIdx][showStoneIdx] then
                leftNumLb:setString((allStoneTb[stoneTabIdx][showStoneIdx].num-count))
            end
            local hasNumLb = tolua.cast(selectStoneSp:getChildByTag(102),"CCLabelTTF")
            if hasNumLb then
                hasNumLb:setString(count)
            end
        end
    end

    local function sliderTouch(handler,object)
        -- 此进度条当前滑动值
        local count = math.floor(object:getValue())
        refreshNum(count)
    end
    local spBg =CCSprite:createWithSpriteFrameName("aD_barBlack.png")
    local spPr =CCSprite:createWithSpriteFrameName("aD_barBlue.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("aD_barIcon.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(0)
    slider:setMaximumValue(0)
    slider:setValue(0)
    slider:setPosition(ccp(self.dialogWidth/2+70,endPosY))
    dialogBg:addChild(slider)

    local function touchAdd()
        if allStoneTb[stoneTabIdx] and allStoneTb[stoneTabIdx][showStoneIdx] then
            if (math.floor(slider:getValue())+1)<=allStoneTb[stoneTabIdx][showStoneIdx].num then
                local count = math.floor(slider:getValue())+1
                slider:setValue(count)
                refreshNum(count)
            end
        end
    end

    local function touchMinus()
        if (math.floor(slider:getValue())-1)>=0 then
            local count = math.floor(slider:getValue())-1
            slider:setValue(count)
            refreshNum(count)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("acc_more_btn.png",touchAdd)
    addSp:setPosition(ccp(slider:getPositionX()+slider:getContentSize().width/2+25+addSp:getContentSize().width/2,endPosY))
    dialogBg:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("acc_less_btn.png",touchMinus)
    minusSp:setPosition(ccp(slider:getPositionX()-slider:getContentSize().width/2-25-minusSp:getContentSize().width/2,endPosY))
    dialogBg:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-6)

    local function saleHandler()
        local saleStoneTb = {}
        if hasSelectNumTb then
            for k,v in pairs(hasSelectNumTb) do
                for kk,vv in pairs(v) do
                    if vv>0 then 
                        if allStoneTb[k][kk] then
                            saleStoneTb[allStoneTb[k][kk].tid or allStoneTb[k][kk].id] = vv
                        end
                    end
                end
            end
        end
        if SizeOfTable(saleStoneTb)<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_wash_no_stone"),28)
            do return end
        end
        local function okHandler()
            local function saleCallBack(rewardData)
                if rewardData then
                    local reward = FormatItem(rewardData)
                    G_showRewardTip(reward)
                end
                closeHandler()
                eventDispatcher:dispatchEvent("alienWeapon.stone.bagRefresh")
            end
            alienWeaponStoneVoApi:requestSaleStone(saleCallBack,saleStoneTb)
        end
        alienWeaponStoneVoApi:showStoneSaleRewardSmallDialog(layerNum+1,okHandler,saleStoneTb)
    end
    local saleItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",saleHandler,nil,getlocal("decompose"),25)
    saleItem:setPosition(ccp(self.dialogWidth/2,45))
    saleItem:setScale(0.75)

    local btnMenu = CCMenu:createWithItem(saleItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    dialogBg:addChild(btnMenu)

    local tvLayerTb = {}
    -- 一行显示5个宝石
    local oneRowNum = 5
    local tvWidth = selectBg:getContentSize().width-10
    local tvHeight = (selectBg:getContentSize().height-80)/2
    local cellHeight = 145
    local iconSclae = 1
    -- 6个layer
    for kk=1,6 do

        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(selectBg:getContentSize().width,selectBg:getContentSize().height-50))
        layer:setAnchorPoint(ccp(0,0))
        layer:setPosition(-9999,0)
        layer:setVisible(false)
        selectBg:addChild(layer)
        tvLayerTb[kk] = layer

        allStoneTb[kk] = alienWeaponStoneVoApi:getStoneByColorExceptEquip(kk)
        -- 显示宝石数量
        local showStoneNum = SizeOfTable(allStoneTb[kk])

        if stoneTabIdx==0 and showStoneNum>0 then
            stoneTabIdx = kk
            layer:setPositionX(0)
            layer:setVisible(true)
        end

        if hasSelectNumTb[kk]==nil then
            hasSelectNumTb[kk] = {}
        end
        
        -- 所有宝石精灵
        local allStoneSpTb = {}
        local function clickIconFunc(object,name,tag)
            if allStoneTv and allStoneTv:getScrollEnable()==true and allStoneTv:getIsScrolled()==false then
                local sIdx = tag-1000
                local iconSp = allStoneSpTb[tag]
                if iconSp==nil then
                    do return end
                end
                if showStoneIdx==sIdx and iconSp==selectStoneSp then
                    do return end
                end
                showStoneIdx = sIdx
                if selectStoneSp then
                    local oldBorderSp = tolua.cast(selectStoneSp:getChildByTag(101),"CCSprite") 
                    if oldBorderSp then
                        oldBorderSp:setVisible(false)
                    end
                end
                local newBorderSp = tolua.cast(iconSp:getChildByTag(101),"CCSprite") 
                if newBorderSp then
                    newBorderSp:setVisible(true)
                end
                selectStoneSp = iconSp
                if slider and allStoneTb[kk][sIdx] then
                    if hasSelectNumTb[kk][sIdx]==nil then
                        slider:setMaximumValue(allStoneTb[kk][sIdx].num)
                        hasSelectNumTb[kk][sIdx] = 0
                        slider:setValue(0)
                    else
                        local tmpValue = hasSelectNumTb[kk][sIdx]
                        slider:setMaximumValue(allStoneTb[kk][sIdx].num)
                        slider:setValue(tmpValue)
                    end
                end
            end
        end
        -- 显示宝石
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return math.ceil(showStoneNum/oneRowNum)
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(tvWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                if idx==0 then
                    allStoneSpTb = {}
                end

                local stoneVo
                for k=1,oneRowNum do
                    local stoneIdx = idx*oneRowNum+k
                    if allStoneTb[kk][stoneIdx] then
                        local stoneVo = allStoneTb[kk][stoneIdx]
                        local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(stoneVo.id)

                        local iconSp = alienWeaponStoneVoApi:getStoneIcon(clickIconFunc,stoneVo)
                        iconSp:setAnchorPoint(ccp(0,0.5))
                        iconSp:setScale(iconSclae)
                        iconSp:setPosition(ccp(12+(iconSp:getContentSize().width*iconSclae+15)*(k-1),cellHeight-5-iconSp:getContentSize().height*iconSclae/2))
                        iconSp:setTag(1000+stoneIdx)
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                        cell:addChild(iconSp,2)

                        allStoneSpTb[1000+stoneIdx] = iconSp

                        local numLb = tolua.cast(iconSp:getChildByTag(12),"CCLabelTTF")
                        if numLb then
                            numLb:setAnchorPoint(ccp(0.5,1))
                            numLb:setPosition(iconSp:getContentSize().width/2,-7)
                        end

                        local skillBg = tolua.cast(iconSp:getChildByTag(13),"CCSprite")
                        if skillBg then
                            skillBg:setAnchorPoint(ccp(1,1))
                            skillBg:setPosition(iconSp:getContentSize().width-3,iconSp:getContentSize().height-3)
                        end

                        local iconBgSp = CCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png")
                        iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSclae/2,iconSp:getPositionY())
                        iconBgSp:setScale(iconSclae)
                        cell:addChild(iconBgSp,1)

                        local selectBorderSp = CCSprite:createWithSpriteFrameName("alien_stone_select.png")
                        selectBorderSp:setPosition(getCenterPoint(iconSp))
                        selectBorderSp:setVisible(false)
                        selectBorderSp:setScale(1/iconSclae)
                        selectBorderSp:setTag(101)
                        iconSp:addChild(selectBorderSp,3)
                        if selectStoneSp==nil then
                            selectBorderSp:setVisible(true)
                            selectStoneSp = iconSp
                            if slider and allStoneTb[kk][stoneIdx] then
                                slider:setMaximumValue(allStoneTb[kk][stoneIdx].num)
                                hasSelectNumTb[kk][stoneIdx] = 0
                                slider:setValue(0)
                            end
                        end

                        local hasSelectNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBgSelected.png",CCRect(15, 15, 1, 1),function()end)
                        hasSelectNumBg:setContentSize(CCSizeMake(95,36))
                        hasSelectNumBg:setAnchorPoint(ccp(0.5,0))
                        hasSelectNumBg:setPosition(iconSp:getContentSize().width/2,5)
                        hasSelectNumBg:setScale(0.85)
                        iconSp:addChild(hasSelectNumBg)

                        local hasSelectNumLb = GetTTFLabelWrap(0,22,CCSizeMake(hasSelectNumBg:getContentSize().width-15,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        hasSelectNumLb:setAnchorPoint(ccp(0.5,0.5))
                        hasSelectNumLb:setPosition(hasSelectNumBg:getPositionX(),hasSelectNumBg:getPositionY()+hasSelectNumBg:getContentSize().height*0.85/2)
                        hasSelectNumLb:setTag(102)
                        iconSp:addChild(hasSelectNumLb)
                    end
                end
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        allStoneTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(selectBg:getContentSize().width-10,selectBg:getContentSize().height-70),nil)
        allStoneTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
        allStoneTv:setAnchorPoint(ccp(0,0))
        allStoneTv:setPosition(ccp(5,8))
        allStoneTv:setMaxDisToBottomOrTop(80)
        layer:addChild(allStoneTv,2)
    end

    local tabFontTb = { 1,2,3,4,5,6 }
    local stoneTabTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        local tabIdx = tag-10
        for k,v in pairs(stoneTabTb) do
            if v:getTag()==(tabIdx+10) then
                v:setEnabled(false)
                stoneTabIdx=tabIdx
            else
                v:setEnabled(true)
            end
        end
        for k,v in pairs(tvLayerTb) do
            if k==tabIdx then
                v:setPositionX(0)
                v:setVisible(true)
            else
                v:setPositionX(-99999)
                v:setVisible(false)
            end
        end
    end

    local tabArray = CCArray:create()
    local tabNum = SizeOfTable(tabFontTb)
    local tabScaleX = 1.25
    local tabScaleY = 0.94
    for k,v in pairs(tabFontTb) do
        local tabItem = CCMenuItemImage:create("alien_stone_tab.png", "alien_stone_tab_down.png","alien_stone_tab_down.png")
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setPosition(ccp(99/2+(k-1)*99+1,selectBg:getContentSize().height-tabItem:getContentSize().height*tabScaleY/2))
        tabItem:setTag(k+10)
        tabItem:setEnabled(true)
        tabItem:setScaleX(tabScaleX)
        tabItem:setScaleY(tabScaleY)
        tabArray:addObject(tabItem)

        local colorSp = CCSprite:createWithSpriteFrameName("alien_stone_small_icon_"..v..".png")
        colorSp:setPosition(getCenterPoint(tabItem))
        colorSp:setScaleX(1/tabScaleX)
        colorSp:setScaleY(1/tabScaleY)
        tabItem:addChild(colorSp)

        stoneTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(layerNum-1)*20-6)
    selectBg:addChild(tabMenu,1)

    onClickTab(stoneTabIdx+10)

    local forbidSpTop = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    forbidSpTop:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    forbidSpTop:setOpacity(0)
    forbidSpTop:setAnchorPoint(ccp(0.5,0))
    forbidSpTop:setPosition(G_VisibleSizeWidth/2,selectBg:getPositionY()-50)
    forbidSpTop:setTouchPriority(-(layerNum-1)*20-5)
    dialogBg:addChild(forbidSpTop,1)

    local forbidSpBottom = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    forbidSpBottom:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    forbidSpBottom:setOpacity(0)
    forbidSpBottom:setAnchorPoint(ccp(0.5,1))
    forbidSpBottom:setPosition(G_VisibleSizeWidth/2,selectBg:getPositionY()-selectBg:getContentSize().height)
    forbidSpBottom:setTouchPriority(-(layerNum-1)*20-5)
    dialogBg:addChild(forbidSpBottom,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function alienStoneSaleSmallDialog:dispose()

    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")

    self.dialogHeight=nil
    self.dialogWidth=nil

    self = nil
end

