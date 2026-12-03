require "luascript/script/componet/tankInfoDialog"

-- 通用的选择舰队的面板
aiTroopsSelectTankDialog = smallDialog:new()
function aiTroopsSelectTankDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = G_VisibleSizeWidth - 40
    nc.dialogHeight = G_VisibleSizeHeight - 200
    
    nc.myTouchSp = nil -- 当前选中的舰船
    nc.keyTable = nil -- 舰队顺序table，里面只有key
    nc.shipTable = nil -- 舰队数据table，里面是键值对

    nc.cellNum = 0
    nc.oneRowNum = 3
    nc.shipIconTb = {}

    return nc
end

function aiTroopsSelectTankDialog:init(params)
    
    self.layerNum = params.layerNum
    local selectOkCallBack = params.callBack
    self.keyTable = params.keyTable
    self.shipTable = params.shipTb

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.boxSp = G_addSp(self.bgLayer, ccp(40,0), "ai_box1.png", {anchorCcp=ccp(0,0)})
    self.qmSp = G_addSp(self.boxSp, ccp(G_getW(self.boxSp)/2,G_getH(self.boxSp)/2), "yh_aiTroops_qm.png", {anchorCcp=ccp(0.5,0.5)})
    
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb62"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-110-100))
    contentBg:setPosition(ccp(self.dialogWidth / 2, 150))
    self.bgLayer:addChild(contentBg)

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
        if selectOkCallBack then
            selectOkCallBack(self.shipTable[id])
        end
        if aiTroopsGuideMgr.isGuiding == true then
            aiTroopsGuideMgr:toNextStep()
        end
        self:close()
    end
    local sureItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall_Down.png", sureHandler, 2, getlocal("ok"), 26)
    sureItem:setAnchorPoint(ccp(0.5, 0.5))
    sureItem:setPosition(self.dialogWidth/2+50, 50)
    sureItem:setScale(0.8)
    G_addLb(sureItem, ccp(G_getW(sureItem)/2,80), getlocal("aiTroops_lb75"), G_getLS(20/0.8,14/0.8), {anchorCcp=ccp(0.5,0)})

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:addChild(sureItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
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
    bottomForbidSp:setPosition(self.dialogWidth/2,125)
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
function aiTroopsSelectTankDialog:initTableView()
    self.cellWidth = self.dialogWidth-10
    self.cellHeight = G_getLS(230,240)
    self.cellNum = SizeOfTable(self.keyTable)
    self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, self.dialogHeight - 250), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(ccp(5, 175))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function aiTroopsSelectTankDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function touch(object, name, tag)
            for k, v in pairs(aiTroopsCfg.shipGroup) do
                if tankCfg[tag].level == v.shipType then
                    if self.boxSp then
                        self.boxSp:removeFromParentAndCleanup(true)
                        self.boxSp = G_addSp(self.bgLayer, ccp(40,0), "ai_box"..v.quality..".png", {anchorCcp=ccp(0,0)})
                    end
                end
            end
            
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
                        local selectBorderSp = tolua.cast(v:getChildByTag(1103),"CCSprite")
                        if selectBorderSp then
                            selectBorderSp:setVisible(false)
                        end
                    end
                end

                -- 此船拥有数量
                local hasNum = self.shipTable[tag][1]
                local selectBorderSp = tolua.cast(touchSp:getChildByTag(1103),"CCSprite")
                if selectBorderSp then
                    selectBorderSp:setVisible(true)
                end
                if aiTroopsGuideMgr.isGuiding == true then
                    aiTroopsGuideMgr:toNextStep()
                end
            end
        end

        local function showTipsFun()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb3"),30)
        end
        
        if self.shipTable ~= nil then

            local iconHeight = 140
            local iconPosXTb = G_getIconSequencePosx(2,185,self.cellWidth/2,self.oneRowNum)
            for k=1,self.oneRowNum do
                local ixs=idx*self.oneRowNum+k
                if self.keyTable[ixs] then

                    local shipKey = self.keyTable[ixs].key
                    local isOk=self.shipTable[shipKey][1]>=aiTroopsCfg.shipNum 
                    local tCfg=self.shipTable[shipKey][2]
                    local sprite = nil
                    if isOk==true then
                        sprite=LuaCCSprite:createWithSpriteFrameName(tCfg.icon, touch)
                    else
                        sprite=LuaCCSprite:createWithSpriteFrameName(tCfg.icon, showTipsFun)
                    end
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

                    local soldiersLbName = GetTTFLabelWrap(getlocal(tCfg.name), G_getLS(G_textSize,16), CCSizeMake(G_textSize * 9, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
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
                    
                    local soldiersLbNum = GetTTFLabel(self.shipTable[shipKey][1].."/"..aiTroopsCfg.shipNum, G_textSize)
                    soldiersLbNum:setAnchorPoint(ccp(0.5, 0.5))
                    soldiersLbNum:setPosition(numSprie:getPositionX(),numSprie:getPositionY()-numSprie:getContentSize().height*numSprie:getScale()/2)
                    sprite:addChild(soldiersLbNum, 2)
                    soldiersLbNum:setTag(2)
                    soldiersLbNum:setScale(1/sprite:getScale())

                    if isOk==false then
                        soldiersLbNum:setColor(G_ColorRed)
                    end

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

function aiTroopsSelectTankDialog:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil
    
    self.myTouchSp = nil 
    self.keyTable = nil 
    self.shipTable = nil 

    self.cellNum = nil
    self.oneRowNum = nil
    self.shipIconTb = nil
end
