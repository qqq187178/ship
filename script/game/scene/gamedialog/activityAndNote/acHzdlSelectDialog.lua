require "luascript/script/componet/tankInfoDialog"

-- 通用的选择舰队的面板
acHzdlSelectDialog = smallDialog:new()
function acHzdlSelectDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = G_VisibleSizeWidth - 40
    nc.dialogHeight = 500
    
    nc.myTouchSp = nil -- 当前选中的舰船

    nc.cellNum = 0
    nc.oneRowNum = 3
    nc.shipIconTb = {}

    return nc
end

function acHzdlSelectDialog:init(allNumList,layerNum,callBack,isSelect)
    
    self.layerNum = layerNum
    local selectOkCallBack = callBack
    self.allNumList=allNumList
    self.isSelect=isSelect

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("ac_hzdl_lb8"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-60-100))
    contentBg:setPosition(ccp(self.dialogWidth / 2, 100))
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
            selectOkCallBack(id)
        end
        self.isSelect=true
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
function acHzdlSelectDialog:initTableView()
    self.cellWidth = self.dialogWidth-10
    self.cellHeight = 180
    self.cellNum = SizeOfTable(self.allNumList)
    self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, self.dialogHeight - 200), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.tv:setPosition(ccp(5, 125))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
end

function acHzdlSelectDialog:close()
    if self.isSelect==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hzdl_lb10"),30)
        do return end
    end

    if self.isUseAmi~=nil and self.bgLayer~=nil then
        local function realClose()
            return self:realClose()
        end
        local fc= CCCallFunc:create(realClose)
        local scaleTo1=CCScaleTo:create(0.1, 1.1);
        local scaleTo2=CCScaleTo:create(0.07, 0.8);

        local acArr=CCArray:create()
        acArr:addObject(scaleTo1)
        acArr:addObject(scaleTo2)
        acArr:addObject(fc)
    
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    else
        self:realClose()
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acHzdlSelectDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function touch(tag)
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                local touchSp = cell:getChildByTag(tag)
                if touchSp==nil or self.myTouchSp==touchSp then
                    do return end
                end
                self.myTouchSp = touchSp
                
                -- 重置所有
                if self.shipIconTb then
                    for k, v in pairs(self.shipIconTb) do
                        local selectBorderSp = tolua.cast(v:getChildByTag(1103),"CCSprite")
                        if selectBorderSp then
                            selectBorderSp:setVisible(false)
                        end
                    end
                end

                local selectBorderSp = tolua.cast(touchSp:getChildByTag(1103),"CCSprite")
                if selectBorderSp then
                    selectBorderSp:setVisible(true)
                end
            end
        end
        
        local iconHeight = 120
        local iconPosXTb = G_getIconSequencePosx(2,185,self.cellWidth/2,self.oneRowNum)
        for k=1,self.oneRowNum do
            local oneObj=self.allNumList[idx*self.oneRowNum+k]
            if oneObj then
                local sprite = G_getItemIcon(oneObj, 80, false, self.layerNum,touch,nil,nil,nil,k)
                sprite:setAnchorPoint(ccp(0.5, 0.5))
                sprite:setTag(k)
                sprite:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                sprite:setScale(iconHeight/sprite:getContentSize().height)
                sprite:setPosition(iconPosXTb[k],self.cellHeight*2/3)
                cell:addChild(sprite)
                self.shipIconTb[k] = sprite

                local selectBorderSp = CCSprite:createWithSpriteFrameName("TeamTankSelected.png")
                selectBorderSp:setPosition(getCenterPoint(sprite))
                selectBorderSp:setTag(1103)
                selectBorderSp:setVisible(false)
                local selScale=(2+sprite:getContentSize().width)/selectBorderSp:getContentSize().width
                selectBorderSp:setScale(selScale)
                sprite:addChild(selectBorderSp,1)
                
                local soldiersLbNum = GetTTFLabelWrap(oneObj.name, G_getLS(20,16),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                soldiersLbNum:setAnchorPoint(ccp(0.5, 1))
                soldiersLbNum:setPosition(sprite:getContentSize().width*0.5,0)
                sprite:addChild(soldiersLbNum)
            end
        end

        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function acHzdlSelectDialog:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil
    
    self.myTouchSp = nil 

    self.cellNum = nil
    self.oneRowNum = nil
    self.shipIconTb = nil
end
