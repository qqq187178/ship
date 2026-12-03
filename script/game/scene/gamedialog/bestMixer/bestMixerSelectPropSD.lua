-- 极品融合器 通用的选择道具的小面板 
bestMixerSelectPropSD = smallDialog:new()
function bestMixerSelectPropSD:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 540
    nc.dialogHeight = 720
    
    nc.myTouchSp = nil -- 当前选中的舰船
    nc.keyTable = nil -- 舰队顺序table，里面只有key
    nc.propTable = nil -- 舰队数据table，里面是键值对

    nc.cellNum = 0
    nc.oneRowNum = 3
    nc.propIconTb = {}

    nc.selectTb = {}

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/superEquip_image_1.plist")
    return nc
end

function bestMixerSelectPropSD:init(params)
    
    self.layerNum = params.layerNum
    local selectOkCallBack = params.callBack
    self.propType = params.type

    self.keyTable,self.propTable = bestMixerVoApi:getPropList(self.propType)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("bestMixer_title_"..self.propType), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)
    
    -- local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    -- contentBg:setAnchorPoint(ccp(0.5,0))
    -- contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-60-100))
    -- contentBg:setPosition(ccp(self.dialogWidth / 2, 100))
    -- self.bgLayer:addChild(contentBg)

    

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.dialogWidth - 12, self.dialogHeight-11)

    -- 全选按钮
    -- local function selectAllHandler()
    --     PlayEffect(audioCfg.mouseClick)
    -- end
    -- local selectAllItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall_Down.png", selectAllHandler, 2, getlocal("selectAll"), 26)
    -- selectAllItem:setAnchorPoint(ccp(0.5, 0.5))
    -- selectAllItem:setPosition(self.dialogWidth/4, 50)
    -- selectAllItem:setScale(0.8)

    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if bestMixerVoApi:checkIsLockStatus()==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8469"),30)
            do return end
        end
        local totalNum = 0
        for k,v in pairs(self.selectTb) do
            if v>0 then
                totalNum = totalNum + v
            else
                self.selectTb[k]=nil
            end
        end
        if totalNum<=0 then
            self:close()
            do return end
        end
        local canPutNum = bestMixerVoApi:getNumForPutIn(self.propType)
        if totalNum>canPutNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_put_prompt_2",{canPutNum}),28)
            do return end
        end
        if selectOkCallBack then
            selectOkCallBack(self.selectTb)
        end
        self:close()
    end
    local sureItem = GetButtonItem("newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", sureHandler, 2, getlocal("ok"), 22)
    sureItem:setAnchorPoint(ccp(0.5, 0.5))
    sureItem:setPosition(self.dialogWidth/2, 50)

    self.selectMaxNum = bestMixerVoApi:getNumForPutIn(self.propType)
    local descLb = GetTTFLabelWrap(getlocal("bestMixer_put_limit",{self.selectMaxNum}),20,CCSizeMake(self.dialogWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(self.dialogWidth/2,100)
    self.bgLayer:addChild(descLb)

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(selectAllItem)
    closeBtn:addChild(sureItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)

    if self:checkShowBar()==true then

        G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth*0.5,140), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-20,80), {anchorCcp=ccp(0.5,0)} )

        local function resetSliderValue(valueNum)
            if valueNum and valueNum >= 0 and self.slider then
                self.slider:setValue(valueNum)
            end
        end

        local function touchNumBg(object, name, tag)
            if self.myTouchSp then
                local id = self.myTouchSp:getTag()
                local propKey = self.keyTable[id].key
                local maxValue = self.propTable[propKey]
                local numLen = string.len(maxValue)
                smallDialog:showSetNumDialog("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(168, 86, 10, 10), true, self.layerNum + 1, numLen, resetSliderValue,getlocal("bestMixer_item_prompt"))
            end
        end
        -- 当前选择数量的背景
        local selectNumBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png", touchNumBg)
        selectNumBg:setAnchorPoint(ccp(0, 0.5))
        selectNumBg:setPosition(15, 180)
        selectNumBg:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
        self.bgLayer:addChild(selectNumBg, 1)

        -- 当前选择数量的label
        local selectNumLb = GetTTFLabel("", G_textSize)
        selectNumLb:setPosition(65, selectNumBg:getPositionY())
        self.bgLayer:addChild(selectNumLb, 2)

        local function sliderTouch(handler, object)
            if self.myTouchSp ~= nil then
                local propKey = self.keyTable[self.myTouchSp:getTag()].key
                local valueNum = tonumber(string.format("%.2f", object:getValue()))
                local count = math.ceil(valueNum)
                if count >= 0 then
                    selectNumLb:setString(count)
                    local selectNumLb = tolua.cast(self.myTouchSp:getChildByTag(1102),"CCLabelTTF")
                    if selectNumLb then
                        selectNumLb:setString(count)
                    end
                    self.selectTb[propKey] = count
                end

                local numLb = tolua.cast(self.myTouchSp:getChildByTag(2),"CCLabelTTF")
                if numLb then
                    local num = self.propTable[propKey] - count
                    numLb:setString(num)
                end
            end
        end
        local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
        local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
        local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
        self.slider = LuaCCControlSlider:create(spBg, spPr, spPr1, sliderTouch)
        self.slider:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
        self.slider:setIsSallow(true)
        
        if #self.propTable > 0 then
            self.slider:setMinimumValue(0)
        else
            self.slider:setMinimumValue(0)
            self.slider:setMaximumValue(self.selectMaxNum)
        end
        
        self.slider:setValue(0)
        self.slider:setPosition(345, selectNumBg:getPositionY()-2)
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
        
        local addSp = LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png", touchAdd)
        addSp:setPosition(ccp(510, selectNumBg:getPositionY()))
        self.bgLayer:addChild(addSp, 1)
        addSp:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
        
        local minusSp = LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png", touchMinus)
        minusSp:setPosition(ccp(168, selectNumBg:getPositionY()))
        self.bgLayer:addChild(minusSp, 1)
        minusSp:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    end
    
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
function bestMixerSelectPropSD:initTableView()
    self.cellWidth = self.dialogWidth-10
    self.cellHeight = 275
    local diffHeight = 230
    if self:checkShowBar()==false then
        self.cellHeight = 220
        diffHeight = 125
    end
    self.cellNum = #self.keyTable
    self.cellNum = math.ceil(self.cellNum/self.oneRowNum)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, self.dialogHeight - 60 - diffHeight), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(ccp(5, diffHeight))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
    if self.cellNum<=0 then
        G_addSp(self.bgLayer, ccp(self.cellWidth/2,diffHeight+(self.dialogHeight - 60 - diffHeight)/2), "newUI_img1.png", {anchorCcp=ccp(0.5,0.5), childNum=1})

        local noRankLb = GetTTFLabelWrap(getlocal("bestMixer_no_prop"),22,CCSizeMake(self.cellWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
        noRankLb:setAnchorPoint(ccp(0.5,0.5))
        noRankLb:setPosition(self.cellWidth/2,diffHeight+(self.dialogHeight - 60 - diffHeight)/2-2)
        self.bgLayer:addChild(noRankLb)
        noRankLb:setColor(ccc3(168,168,168))
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function bestMixerSelectPropSD:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function touchHandler(object, name, tag)
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                -- if G_checkClickEnable() == false then
                --     do return end
                -- else
                --     base.setWaitTime = G_getCurDeviceMillTime()
                -- end
                PlayEffect(audioCfg.mouseClick)
                -- 是否有此精灵
                local touchSp = cell:getChildByTag(tag)
                if touchSp==nil or (self.myTouchSp==touchSp and self:checkShowBar()==true) then
                    do return end
                end
                self.myTouchSp = touchSp
                -- 进度条
                if self:checkShowBar()==true then
                    -- 重置所有船的数量
                    if self.propIconTb then
                        for k, v in pairs(self.propIconTb) do
                            local tmpKey = self.keyTable[tonumber(k)].key
                            -- 已选择数量的，不隐藏
                            if self.selectTb[tmpKey] and self.selectTb[tmpKey]>0 then
                            else -- 未选择的，隐藏
                                local selectNumBg = tolua.cast(v:getChildByTag(1101),"CCSprite")
                                if selectNumBg then
                                    selectNumBg:setVisible(false)
                                end
                                local selectNumLb = tolua.cast(v:getChildByTag(1102),"CCLabelTTF")
                                if selectNumLb then
                                    selectNumLb:setString("")
                                    selectNumLb:setVisible(false)
                                end
                            end
                            
                            local selectBorderSp = tolua.cast(v:getChildByTag(1103),"CCSprite")
                            if selectBorderSp then
                                selectBorderSp:setVisible(false)
                            end
                        end
                    end
                    local propKey = self.keyTable[tag].key
                    -- 此船拥有数量
                    local hasNum = self.propTable[propKey]
                    local selectNumBg = tolua.cast(touchSp:getChildByTag(1101),"CCSprite")
                    local selectNumLb = tolua.cast(touchSp:getChildByTag(1102),"CCLabelTTF")
                    local selectBorderSp = tolua.cast(touchSp:getChildByTag(1103),"CCSprite")
                    if selectBorderSp and selectNumBg then
                        selectBorderSp:setVisible(true)
                        selectNumBg:setVisible(true)
                    end
                    local propNumLb = tolua.cast(touchSp:getChildByTag(2),"CCLabelTTF")
                    if selectNumLb and propNumLb then

                        selectNumLb:setVisible(true)

                        local selectNum = self.selectTb[propKey] or 0
                        local propCount = hasNum - selectNum
                        selectNumLb:setString(selectNum)
                        propNumLb:setString(propCount)
                        if self.slider then
                            self.slider:setMaximumValue(math.min(hasNum,self.selectMaxNum))
                            self.slider:setValue(selectNum)
                        end
                    end
                else -- 对号
                    local propKey = self.keyTable[tag].key
                    if self.selectTb[propKey]==nil then
                        touchSp:setOpacity(150)
                        local iconSp = tolua.cast(touchSp:getChildByTag(1104),"CCSprite")
                        if iconSp then
                            iconSp:setOpacity(150)
                        end
                        local checkSp = tolua.cast(touchSp:getChildByTag(1105),"CCSprite")
                        if checkSp then
                            checkSp:setVisible(true)
                        end
                        self.selectTb[propKey] = 1
                    else
                        touchSp:setOpacity(255)
                        local iconSp = tolua.cast(touchSp:getChildByTag(1104),"CCSprite")
                        if iconSp then
                            iconSp:setOpacity(255)
                        end
                        local checkSp = tolua.cast(touchSp:getChildByTag(1105),"CCSprite")
                        if checkSp then
                            checkSp:setVisible(false)
                        end
                        self.selectTb[propKey] = nil
                    end
                end
            end
        end
        
        if self.propTable ~= nil then

            local iconHeight = 155
            local iconPosXTb = G_getIconSequencePosx(2,185,self.cellWidth/2,self.oneRowNum)
            for k=1,self.oneRowNum do
                local propIdx = idx*self.oneRowNum+k
                if self.keyTable[propIdx] then
                    local propKey = self.keyTable[propIdx].key
                    local itemData = bestMixerVoApi:getPropConfigByKey(self.propType,propKey)
                    local sprite = LuaCCSprite:createWithSpriteFrameName(itemData.iconbg,touchHandler)
                    sprite:setAnchorPoint(ccp(0.5, 0.5))
                    sprite:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                    sprite:setScale(iconHeight/sprite:getContentSize().height)
                    sprite:setPosition(iconPosXTb[k],self.cellHeight*2/3)
                    sprite:setTag(propIdx)
                    cell:addChild(sprite)
                    self.propIconTb[tostring(propIdx)] = sprite

                    local iconSp = CCSprite:createWithSpriteFrameName(itemData.pic)
                    iconSp:setAnchorPoint(ccp(0.5, 0.5))
                    iconSp:setScale(((iconHeight-20)/iconSp:getContentSize().width)/sprite:getScale())
                    iconSp:setPosition(getCenterPoint(sprite))
                    iconSp:setTag(1104)
                    sprite:addChild(iconSp, 1)

                    if itemData.iconBox then
                        local iconBox = CCSprite:createWithSpriteFrameName(itemData.iconBox)
                        iconBox:setAnchorPoint(ccp(0.5,0.5))
                        iconBox:setPosition(getCenterPoint(sprite))
                        iconBox:setScale(sprite:getContentSize().width*(itemData.type=="badge" and 0.65 or 1)/iconBox:getContentSize().width)
                        sprite:addChild(iconBox,2)
                    end

                    if itemData.partIcon then
                        local partIcon = CCSprite:createWithSpriteFrameName(itemData.partIcon)
                        partIcon:setAnchorPoint(ccp(1,1))
                        partIcon:setPosition(sprite:getContentSize().width,sprite:getContentSize().height)
                        partIcon:setScale((iconHeight*0.15)/partIcon:getContentSize().height)
                        sprite:addChild(partIcon,3)
                    end

                    if itemData.isFragment then
                        local fragmentSp = CCSprite:createWithSpriteFrameName(itemData.isFragment)
                        fragmentSp:setAnchorPoint(ccp(0,1))
                        local diff = 0
                        if self.propType == 4 then
                            diff = 8
                        elseif self.propType == 3 then
                            diff = 3
                        end
                        fragmentSp:setPosition(diff,sprite:getContentSize().height-diff)
                        fragmentSp:setScale((iconHeight*0.15)/fragmentSp:getContentSize().height)
                        sprite:addChild(fragmentSp,3) 
                    end

                    local soldiersLbName = GetTTFLabelWrap(itemData.name, G_getLS(20, 16), CCSizeMake(150, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                    soldiersLbName:setAnchorPoint(ccp(0.5, 1))
                    soldiersLbName:setPosition(sprite:getContentSize().width/2,-5)
                    soldiersLbName:setScale(1/sprite:getScale())
                    sprite:addChild(soldiersLbName, 4)

                    if self:checkShowBar()==true then
                        local selectBorderSp = CCSprite:createWithSpriteFrameName("TeamTankSelected.png")
                        selectBorderSp:setPosition(getCenterPoint(sprite))
                        selectBorderSp:setTag(1103)
                        selectBorderSp:setVisible(false)
                        selectBorderSp:setScale(((iconHeight+20)/selectBorderSp:getContentSize().height)/sprite:getScale())
                        sprite:addChild(selectBorderSp,2)

                        local selectNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBgSelected.png",CCRect(15, 15, 1, 1),function()end)
                        selectNumBg:setContentSize(CCSizeMake(95,36))
                        selectNumBg:setAnchorPoint(ccp(0.5,0))
                        selectNumBg:setPosition(sprite:getContentSize().width/2,5)
                        selectNumBg:setTag(1101)
                        selectNumBg:setScale(1/sprite:getScale())
                        selectNumBg:setVisible(false)
                        sprite:addChild(selectNumBg,2)

                        local selectNumLb = GetTTFLabel("",G_textSize)
                        selectNumLb:setAnchorPoint(ccp(0.5,0.5))
                        selectNumLb:setPosition(selectNumBg:getPositionX(),selectNumBg:getPositionY()+selectNumBg:getContentSize().height*selectNumBg:getScale()/2)
                        selectNumLb:setScale(1/sprite:getScale())
                        selectNumLb:setTag(1102)
                        selectNumLb:setVisible(false)
                        sprite:addChild(selectNumLb,3)
                        
                        local numSprie = LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png", CCRect(15, 15, 1, 1), function()end)
                        numSprie:setContentSize(CCSizeMake(130, 36))
                        numSprie:setAnchorPoint(ccp(0.5, 1))
                        numSprie:setPosition(soldiersLbName:getPositionX(),soldiersLbName:getPositionY()-soldiersLbName:getContentSize().height*soldiersLbName:getScale()-5)
                        numSprie:setScale(1/sprite:getScale())
                        sprite:addChild(numSprie, 1)

                        local soldiersLbNum = GetTTFLabel(self.propTable[propKey], G_textSize)
                        soldiersLbNum:setAnchorPoint(ccp(0.5, 0.5))
                        soldiersLbNum:setPosition(numSprie:getPositionX(),numSprie:getPositionY()-numSprie:getContentSize().height*numSprie:getScale()/2)
                        sprite:addChild(soldiersLbNum, 2)
                        soldiersLbNum:setTag(2)
                        soldiersLbNum:setScale(1/sprite:getScale())
                    else
                        sprite:setPosition(iconPosXTb[k],self.cellHeight/2+15)

                        local checkSp=CCSprite:createWithSpriteFrameName("superEquip_advance_check.png")
                        checkSp:setPosition(sprite:getContentSize().width/2,sprite:getContentSize().height/2-5)
                        checkSp:setTag(1105)
                        checkSp:setScale(0.9/sprite:getScale())
                        checkSp:setVisible(false)
                        sprite:addChild(checkSp,5)
                    end

                    local function showInfoHandler(hd, fn, idx)
                        if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                            if G_checkClickEnable() == false then
                                do return end
                            else
                                base.setWaitTime = G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            bestMixerVoApi:showPropDetailDialog(self.layerNum+1,self.propType,itemData.key,itemData)
                        end
                    end
                    local tipItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfoHandler)
                    tipItem:setScale(1/sprite:getScale())
                    if self.propType == 3 or self.propType == 5 then
                        tipItem:setAnchorPoint(ccp(1,0))
                        tipItem:setPosition(sprite:getContentSize().width,0)
                    else
                        tipItem:setAnchorPoint(ccp(1,1))
                        tipItem:setPosition(sprite:getContentSize().width,sprite:getContentSize().height)
                    end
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

-- 是否显示进度条(道具能叠加的，才会显示进度条选择数量)
function bestMixerSelectPropSD:checkShowBar()
    if self.propType==2 then
        return false 
    else
        return true
    end
end

function bestMixerSelectPropSD:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil
    
    self.myTouchSp = nil 
    self.keyTable = nil 
    self.propTable = nil 


    self.cellNum = nil
    self.oneRowNum = nil
    self.propIconTb = nil

    self.selectTb = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/superEquip/superEquip_image_1.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquip_image_1.pvr.ccz")
end
