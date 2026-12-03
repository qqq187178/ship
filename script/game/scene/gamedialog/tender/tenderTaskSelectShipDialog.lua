require "luascript/script/componet/tankInfoDialog"

-- 通用的选择舰队的面板
tenderTaskSelectShipDialog = smallDialog:new()
function tenderTaskSelectShipDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = G_VisibleSizeWidth - 40
    nc.dialogHeight = G_VisibleSizeHeight - 240
    
    nc.myTouchSp = nil -- 当前选中的舰船
    nc.keyTable = nil -- 舰队顺序table，里面只有key
    nc.shipTable = nil -- 舰队数据table，里面是键值对
    nc.defaultNum = nil -- 默认选择的数量
    nc.selectPoint = nil -- 已经选择的积分数
    nc.needPoint = nil -- 总共需要多少积分

    nc.cellNum = 0
    nc.oneRowNum = 3
    nc.shipIconTb = {}
    nc.selectPointLb = nil

    return nc
end

function tenderTaskSelectShipDialog:init(params)
    
    self.layerNum = params.layerNum
    local selectOkCallBack = params.callBack
    self.keyTable = params.keyTable
    self.shipTable = params.shipTb
    self.defaultNum = params.defaultNum
    self.selectPoint = params.selectPoint
    self.needPoint = params.needPoint

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("choiceFleet"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-60-100))
    contentBg:setPosition(ccp(self.dialogWidth / 2, 100))
    self.bgLayer:addChild(contentBg)
    
    self.selectPointLb = GetTTFLabelWrap(getlocal("tender_task_select_point",{self.selectPoint,self.needPoint}), G_textSize, CCSizeMake(self.dialogWidth-50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.selectPointLb:setAnchorPoint(ccp(0.5, 0.5))
    self.selectPointLb:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height-30)
    self.selectPointLb:setColor(G_ColorGreen)
    contentBg:addChild(self.selectPointLb)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.dialogWidth - 3, self.dialogHeight+2)

    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if self.myTouchSp == nil then
            self:close()
            do return end
        end
        local id = self.myTouchSp:getTag()
        local valueNum = tonumber(string.format("%.2f", self.slider:getValue()))
        local num = math.ceil(valueNum)
        if selectOkCallBack then
            selectOkCallBack(id, num)
        end
        self:close()
    end
    local sureItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall_Down.png", sureHandler, 2, getlocal("ok"), 26)
    sureItem:setAnchorPoint(ccp(0.5, 0.5))
    sureItem:setPosition(self.dialogWidth/2, 50)
    sureItem:setScale(0.8)

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:addChild(sureItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= 0 and self.slider then
            self.slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object, name, tag)
        if self.myTouchSp then
            local id = self.myTouchSp:getTag()
            local maxValue = self.shipTable[id][1]
            local numLen = string.len(maxValue)
            smallDialog:showSetNumDialog("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(168, 86, 10, 10), true, self.layerNum + 1, numLen, resetSliderValue)
        end
    end
    -- 当前选择数量的背景
    local selectNumBg = LuaCCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png", touchNumBg)
    selectNumBg:setAnchorPoint(ccp(0, 0.5))
    selectNumBg:setPosition(15, 140)
    selectNumBg:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.bgLayer:addChild(selectNumBg, 1)

    -- 当前选择数量的label
    local selectNumLb = GetTTFLabel("", G_textSize)
    selectNumLb:setPosition(80, selectNumBg:getPositionY())
    self.bgLayer:addChild(selectNumLb, 2)

    local function sliderTouch(handler, object)
        if self.myTouchSp ~= nil then

            local valueNum = tonumber(string.format("%.2f", object:getValue()))
            local count = math.ceil(valueNum)
            if count > 0 then
                selectNumLb:setString(count)
                local selectNumLb = tolua.cast(self.myTouchSp:getChildByTag(1102),"CCLabelTTF")
                if selectNumLb then
                    selectNumLb:setString(count)
                end
            end

            local numLb = tolua.cast(self.myTouchSp:getChildByTag(2),"CCLabelTTF")
            if numLb then
                local num = self.shipTable[self.myTouchSp:getTag()][1] - count
                numLb:setString(num)
            end

            self:refreshSelectPointLb(self.myTouchSp:getTag(),count)
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    local spPr = CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png")
    self.slider = LuaCCControlSlider:create(spBg, spPr, spPr1, sliderTouch)
    self.slider:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.slider:setIsSallow(true)
    
    if #self.shipTable > 0 then
        self.slider:setMinimumValue(1.0)
    else
        self.slider:setMinimumValue(1)
        self.slider:setMaximumValue(0)
    end
    
    self.slider:setValue(1)
    self.slider:setPosition(365, selectNumBg:getPositionY())
    self.slider:setTag(99)
    self.bgLayer:addChild(self.slider, 2)
    selectNumLb:setString(math.ceil(self.slider:getValue()))

    local function touchAdd()
        if self.slider then
            self.slider:setValue(self.slider:getValue() + 1)
        end
    end
    
    local function touchMinus()
        if self.slider and self.slider:getValue() - 1 > 0 then
            self.slider:setValue(self.slider:getValue() - 1)
        end
    end
    
    local addSp = LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png", touchAdd)
    addSp:setPosition(ccp(560, selectNumBg:getPositionY()))
    self.bgLayer:addChild(addSp, 1)
    addSp:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    
    local minusSp = LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png", touchMinus)
    minusSp:setPosition(ccp(168, selectNumBg:getPositionY()))
    self.bgLayer:addChild(minusSp, 1)
    minusSp:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    
    self:initTableView()

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(self.dialogWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.dialogWidth/2,self.dialogHeight-75)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(self.dialogWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(self.dialogWidth/2,185)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function tenderTaskSelectShipDialog:initTableView()
    self.cellWidth = self.dialogWidth-10
    self.cellHeight = 230
    self.cellNum = SizeOfTable(self.keyTable)
    self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, self.dialogHeight - 120 - 200), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(ccp(5, 185))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tenderTaskSelectShipDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function touch(object, name, tag)
            
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end

                PlayEffect(audioCfg.mouseClick)
                local touchSp = cell:getChildByTag(tag)
                if touchSp==nil or self.myTouchSp==touchSp then
                    do return end
                end
                self.myTouchSp = touchSp

                -- 重置所有船的数量
                if self.shipIconTb then
                    for k, v in pairs(self.shipIconTb) do
                        local numLb = tolua.cast(v:getChildByTag(2), "CCLabelTTF")
                        if numLb then
                            numLb:setString(self.shipTable[k][1]) 
                        end
                        local selectNumBg = tolua.cast(v:getChildByTag(1101),"CCSprite")
                        if selectNumBg then
                            selectNumBg:setVisible(false)
                        end
                        local selectNumLb = tolua.cast(v:getChildByTag(1102),"CCLabelTTF")
                        if selectNumLb then
                            selectNumLb:setString("")
                            selectNumLb:setVisible(false)
                        end
                        local selectBorderSp = tolua.cast(v:getChildByTag(1103),"CCSprite")
                        if selectBorderSp then
                            selectBorderSp:setVisible(false)
                        end
                    end
                end

                -- 此船拥有数量
                local hasNum = self.shipTable[tag][1]
                local selectNumBg = tolua.cast(touchSp:getChildByTag(1101),"CCSprite")
                local selectNumLb = tolua.cast(touchSp:getChildByTag(1102),"CCLabelTTF")
                local selectBorderSp = tolua.cast(touchSp:getChildByTag(1103),"CCSprite")
                if selectBorderSp and selectNumBg then
                    selectBorderSp:setVisible(true)
                    selectNumBg:setVisible(true)
                end
                local shipNumLb = tolua.cast(touchSp:getChildByTag(2),"CCLabelTTF")
                if selectNumLb and shipNumLb then

                    selectNumLb:setVisible(true)

                    local soldierCount = self.shipTable[tag][1] - self.defaultNum
                    selectNumLb:setString(self.defaultNum)
                    shipNumLb:setString(soldierCount)
                    if self.slider then
                        local fleet = {}
                        fleet["a"..tag] = 1
                        local needSelectNum = math.ceil(self.needPoint/tenderVoApi:getTaskCostGems("o",fleet,1))
                        needSelectNum = math.min(needSelectNum,hasNum)
                        self.slider:setMaximumValue(needSelectNum)
                        self.slider:setValue(self.defaultNum)
                    end
                end
            end
        end
        
        if self.shipTable ~= nil then

            local iconHeight = 140
            local iconPosXTb = G_getIconSequencePosx(2,185,self.cellWidth/2,self.oneRowNum)
            for k=1,self.oneRowNum do

                if self.keyTable[idx*self.oneRowNum+k] then

                    local shipKey = self.keyTable[idx*self.oneRowNum+k].key
                    local sprite = LuaCCSprite:createWithSpriteFrameName(tankCfg[shipKey].icon, touch)
                    sprite:setAnchorPoint(ccp(0.5, 0.5))
                    sprite:setTag(shipKey)
                    sprite:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                    sprite:setScale(iconHeight/sprite:getContentSize().height)
                    sprite:setPosition(iconPosXTb[k],self.cellHeight*2/3)
                    cell:addChild(sprite, 2)
                    self.shipIconTb[shipKey] = sprite

                    local selectBorderSp = CCSprite:createWithSpriteFrameName("TeamTankSelected.png")
                    selectBorderSp:setPosition(getCenterPoint(sprite))
                    selectBorderSp:setTag(1103)
                    selectBorderSp:setVisible(false)
                    sprite:addChild(selectBorderSp,1)

                    local selectNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBgSelected.png",CCRect(15, 15, 1, 1),function()end)
                    selectNumBg:setContentSize(CCSizeMake(95,36))
                    selectNumBg:setAnchorPoint(ccp(0.5,0))
                    selectNumBg:setPosition(sprite:getContentSize().width/2,5)
                    selectNumBg:setTag(1101)
                    selectNumBg:setScale(1/sprite:getScale())
                    selectNumBg:setVisible(false)
                    sprite:addChild(selectNumBg)

                    local selectNumLb = GetTTFLabel("",G_textSize)
                    selectNumLb:setAnchorPoint(ccp(0.5,0.5))
                    selectNumLb:setPosition(selectNumBg:getPositionX(),selectNumBg:getPositionY()+selectNumBg:getContentSize().height*selectNumBg:getScale()/2)
                    selectNumLb:setScale(1/sprite:getScale())
                    selectNumLb:setTag(1102)
                    selectNumLb:setVisible(false)
                    sprite:addChild(selectNumLb)

                    local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[shipKey].name), G_textSize, CCSizeMake(G_textSize * 9, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                    soldiersLbName:setAnchorPoint(ccp(0.5, 1))
                    soldiersLbName:setPosition(sprite:getContentSize().width/2,-5)
                    soldiersLbName:setScale(1/sprite:getScale())
                    sprite:addChild(soldiersLbName, 2)
                    
                    local numSprie = LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png", CCRect(15, 15, 1, 1), function()end)
                    numSprie:setContentSize(CCSizeMake(130, 36))
                    numSprie:setAnchorPoint(ccp(0.5, 1))
                    numSprie:setPosition(soldiersLbName:getPositionX(),soldiersLbName:getPositionY()-soldiersLbName:getContentSize().height*soldiersLbName:getScale()-5)
                    numSprie:setScale(1/sprite:getScale())
                    sprite:addChild(numSprie, 1)

                    local soldiersLbNum = GetTTFLabel(self.shipTable[shipKey][1], G_textSize)
                    soldiersLbNum:setAnchorPoint(ccp(0.5, 0.5))
                    soldiersLbNum:setPosition(numSprie:getPositionX(),numSprie:getPositionY()-numSprie:getContentSize().height*numSprie:getScale()/2)
                    sprite:addChild(soldiersLbNum, 2)
                    soldiersLbNum:setTag(2)
                    soldiersLbNum:setScale(1/sprite:getScale())

                    local function showInfoHandler(hd, fn, idx)
                        if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                            if G_checkClickEnable() == false then
                                do return end
                            else
                                base.setWaitTime = G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            tankInfoDialog:create(nil, shipKey, self.layerNum + 1)
                        end
                    end
                    local tipItem = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor_Down.png", showInfoHandler)
                    tipItem:setScale(0.85/sprite:getScale())
                    tipItem:setAnchorPoint(ccp(0,1))
                    tipItem:setPosition(-4,sprite:getContentSize().height+3)
                    local tipMenu = CCMenu:createWithItem(tipItem)
                    tipMenu:setPosition(0,0)
                    tipMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                    sprite:addChild(tipMenu, 5)
                end
            end
        end
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function tenderTaskSelectShipDialog:refreshSelectPointLb(key,num)
    if self.selectPointLb then
        local cost = {}
        cost["a"..key] = num
        local addPoint = tenderVoApi:getTaskCostGems("o",cost,1)
        self.selectPointLb:setString(getlocal("tender_task_select_point",{self.selectPoint+addPoint,self.needPoint}))
    end
end

function tenderTaskSelectShipDialog:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil
    
    self.myTouchSp = nil 
    self.keyTable = nil 
    self.shipTable = nil 
    self.defaultNum = nil 
    self.selectPoint = nil 
    self.needPoint = nil 

    self.cellNum = nil
    self.oneRowNum = nil
    self.shipIconTb = nil
    self.selectPointLb = nil
end
