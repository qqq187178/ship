require "luascript/script/componet/tankInfoDialog"

-- 通用的选择舰队的面板
selectFleetSmallDialog = smallDialog:new()
function selectFleetSmallDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_VisibleSizeHeight - 300
    
    nc.myTouchSp = nil -- 当前选中的舰船
    nc.keyTable = nil -- 舰队顺序table，里面只有key
    nc.shipTable = nil -- 舰队数据table，里面是键值对
    nc.troopNum = nil -- 带兵量

    nc.cellNum = 0
    nc.oneRowNum = 3
    nc.shipIconTb = {}

    return nc
end

function selectFleetSmallDialog:init(params)
    
    self.layerNum = params.layerNum
    local selectOkCallBack = params.callBack
    self.keyTable = params.keyTable
    self.shipTable = params.shipTb
    self.troopNum = params.troopNum
    self.defaulNum = params.defaulNum

    

    local function close()
        self:close()
    end
    self.bgLayer,self.dialogLayer=G_getSmallDialogBase(self.dialogWidth, self.dialogHeight, "choiceFleet", close, self.layerNum, 9)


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

    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 50), getlocal("ok"), G_UI_Btn5, G_UI_Btn5, sureHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=9})


    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= 0 and self.slider then
            self.slider:setValue(valueNum)
        end
    end

    local function sliderTouch(handler, object)
        if self.myTouchSp ~= nil then

            local valueNum = tonumber(string.format("%.2f", object:getValue()))
            local count = math.ceil(valueNum)
            self.sliderLb:setString(count)
            if count > 0 then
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
        end
    end
    local numBkg=nil
    self.slider,self.sliderLb,numBkg=G_GetSlider(self.bgLayer, self.layerNum, 7, ccp(365, 120), 1, 1, sliderTouch)
    

    local function touchNumBg(object, name, tag)
        if self.myTouchSp then
            local id = self.myTouchSp:getTag()
            local maxValue = math.min(self.troopNum, self.shipTable[id][1])
            local numLen = string.len(maxValue)
            smallDialog:showSetNumDialog("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(168, 86, 10, 10), true, self.layerNum + 1, numLen, resetSliderValue)
        end
    end
     local contentBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png", touchNumBg)
    contentBg:setAnchorPoint(ccp(0.5,0.5))
    contentBg:setPosition(G_getC(numBkg))
    contentBg:setOpacity(0)
    contentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    numBkg:addChild(contentBg)

    if #self.shipTable > 0 then
        self.slider:setMinimumValue(1.0)
    else
        self.slider:setMinimumValue(1)
        self.slider:setMaximumValue(0)
    end
    
    self.slider:setValue(1)
    self.slider:setTag(99)


    
    
    self:initTableView()

    
    self:show()
end

--设置对话框里的tableView
function selectFleetSmallDialog:initTableView()
    self.cellWidth = self.dialogWidth-10
    self.cellHeight = G_getLS(230,240)
    self.cellNum = SizeOfTable(self.keyTable)
    self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, self.dialogHeight - 60 - 200), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(ccp(5, 185))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
    G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 180), {anchorCcp=ccp(0,0), childNum=0, layerNum=self.layerNum, callFun=function()end, touchNum=6, opacity=0} )
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function selectFleetSmallDialog:eventHandler(handler, fn, idx, cel)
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

                    if self.troopNum >= self.shipTable[tag][1] then
                        selectNumLb:setString(self.shipTable[tag][1])
                        self.slider:setMaximumValue(self.shipTable[tag][1])
                        self.slider:setValue(self.shipTable[tag][1])
                        shipNumLb:setString("0")
                    else
                        
                        local soldierCount = self.shipTable[tag][1] - self.troopNum
                        selectNumLb:setString(self.troopNum)
                        self.slider:setMaximumValue(self.troopNum)
                        self.slider:setValue(self.troopNum)
                        shipNumLb:setString(soldierCount)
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
                    local sprite = tankVoApi:getFleetPicSp(shipKey,touch,4,true,nil,nil,nil,{showSkill=1,skillX=29,skillY=iconHeight-65})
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

                    local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[shipKey].name), G_getLS(G_textSize,16), CCSizeMake(G_textSize * 9, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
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
                    tipItem:setPosition(-8,sprite:getContentSize().height+7)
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

function selectFleetSmallDialog:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil
    
    self.myTouchSp = nil 
    self.keyTable = nil 
    self.shipTable = nil 
    self.troopNum = nil 
    self.defaulNum = nil 

    self.cellNum = nil
    self.oneRowNum = nil
    self.shipIconTb = nil
end
