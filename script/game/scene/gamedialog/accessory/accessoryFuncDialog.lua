-- 配件工厂
accessoryFuncDialog = commonDialog:new()

function accessoryFuncDialog:new(layerNum)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.layerNum = layerNum
    
    spriteController:addPlist("public/reactor/reactorActionImage1.plist")
    spriteController:addTexture("public/reactor/reactorActionImage1.pvr.ccz")
    
    spriteController:addPlist("public/reactor/reactorActionImage2.plist")
    spriteController:addTexture("public/reactor/reactorActionImage2.pvr.ccz")
    return nc
end

function accessoryFuncDialog:initFunctionTb()
    
    local tipFontSize = 25
    
    self.functionTb = {}
    
    -- 配件
    local function callFunc1()
        accessoryVoApi:showAccessoryDialog(sceneGame, self.layerNum + 1)
    end
    local function infoFunc1()
        
    end
    local alienTechTb = {icon = "public/reactor/reactor_btn1.jpg", nameKey = "accessory", callBack = callFunc1, callBack2 = infoFunc1, index = 1}
    table.insert(self.functionTb, alienTechTb)
    
    -- 配件反应堆
    local function callFunc2()
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
            if otherGuideMgr.curStep==121 then
                otherGuideMgr:toNextStep(122)
            end
        end
        reactorVoApi:showMainDialog(self.layerNum + 1)
    end
    local function infoFunc2()
    end
    local alienResourceTb = {icon = "public/reactor/reactor_btn2.jpg", nameKey = "reactor_name", callBack = callFunc2, callBack2 = infoFunc2, index = 2}
    table.insert(self.functionTb, alienResourceTb)
    
    -- 按钮排序
    local function sortAsc(a, b)
        if a and b and a.index and b.index and tonumber(a.index) and tonumber(b.index) then
            return a.index < b.index
        end
    end
    table.sort(self.functionTb, sortAsc)
end

--设置对话框里的tableView
function accessoryFuncDialog:initTableView()

    if reactorVoApi:isOpen() then
        eventDispatcher:dispatchEvent("guid.reactor.start")
    end
    
    self.panelLineBg:setVisible(false)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/reactor/reactor_funcBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 83)
    G_setIphoneXBgScale(topBg)
    self.bgLayer:addChild(topBg)
    
    local labelViewPosX = 50
    local labelViewPosY = G_VisibleSizeHeight - 210
    G_addLabelView(self.bgLayer, self.layerNum, ccp(labelViewPosX, labelViewPosY),
    CCSizeMake(540, 110), getlocal("accessory_factoryTopDesc"), {fontsize = G_getLS(20, 16)})
    
    self:initFunctionTb()
    
    self.tvNum = SizeOfTable(self.functionTb)
    self.cellWidth = G_VisibleSizeWidth
    self.cellHeight = 350
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width, self.bgLayer:getContentSize().height - 20 - 230), nil)
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(ccp(0, 20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function accessoryFuncDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function clickCellHandler()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.functionTb[idx + 1].callBack()
            end
        end
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png", CCRect(20, 20, 10, 10), clickCellHandler)
        backSprie:setContentSize(CCSizeMake(self.cellWidth, self.cellHeight))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0.5, 0.5))
        backSprie:setTag(1000 + idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        backSprie:setOpacity(0)
        backSprie:setPosition(self.cellWidth/2, self.cellHeight/2)
        cell:addChild(backSprie)
        
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local mIcon = CCSprite:create(self.functionTb[idx + 1].icon)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        mIcon:setAnchorPoint(ccp(0.5, 0.5))
        mIcon:setPosition(getCenterPoint(backSprie))
        backSprie:addChild(mIcon)
        
        if idx == 0 then
            
            local mainIconSp = CCSprite:createWithSpriteFrameName("reactor_accMainIcon.png")
            mainIconSp:setPosition(mIcon:getContentSize().width / 2, mIcon:getContentSize().height / 2 + 15)
            mIcon:addChild(mainIconSp)
            
            local posx, posy = mainIconSp:getPosition()
            local delay = CCDelayTime:create(0.2)
            local moveto = CCMoveTo:create(1.2, ccp(posx, posy + 15))
            local moveback = CCMoveTo:create(1.2, ccp(posx, posy))
            local moveArr = CCArray:create()
            moveArr:addObject(delay)
            moveArr:addObject(moveto)
            moveArr:addObject(moveback)
            local moveSeq = CCSequence:create(moveArr)
            mainIconSp:runAction(CCRepeatForever:create(moveSeq))
            
            local lightSp = CCSprite:createWithSpriteFrameName("reactor_accLight1.png")
            lightSp:setScale(2)
            lightSp:setPosition(mIcon:getContentSize().width / 2 - 5, mIcon:getContentSize().height / 2 + 50)
            mIcon:addChild(lightSp)
            
            G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
            
            local pfAction = G_getImageSequenceAnimate("reactor_accLight", 1, 10, 0.07, true)
            lightSp:runAction(pfAction)
        else
            reactorVoApi:getReactorIconAndEffect(mIcon, mIcon:getContentSize().width / 2, mIcon:getContentSize().height / 2)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        
    end
end

--用户处理特殊需求,没有可以不写此方法
function accessoryFuncDialog:doUserHandler()
    
end

function accessoryFuncDialog:dispose()
    
    self.bgLayer = nil
    self.layerNum = nil
    self = nil
    
    spriteController:removeTexture("public/reactor/reactor_funcBg.jpg")
    spriteController:removeTexture("public/reactor/reactor_btn1.jpg")
    spriteController:removeTexture("public/reactor/reactor_btn2.jpg")
    
    spriteController:removePlist("public/reactor/reactorActionImage1.plist")
    spriteController:removeTexture("public/reactor/reactorActionImage1.pvr.ccz")
    
    spriteController:removePlist("public/reactor/reactorActionImage2.plist")
    spriteController:removeTexture("public/reactor/reactorActionImage2.pvr.ccz")
end
