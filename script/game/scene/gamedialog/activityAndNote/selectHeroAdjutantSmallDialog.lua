-- require "luascript/script/componet/tankInfoDialog"

-- 选择副官的面板
selectHeroAdjutantSmallDialog = smallDialog:new()
function selectHeroAdjutantSmallDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = nil
    nc.dialogHeight = nil
    
    nc.myTouchSp = nil -- 当前选中的舰船
    nc.keyTable = nil -- 舰队顺序table，里面只有key
    nc.adjIdTb = nil -- 舰队数据table，里面是键值对
    -- nc.troopNum = nil -- 带兵量

    nc.cellNum = 0
    nc.oneRowNum = 4
    nc.shipIconTb = {}

    return nc
end

function selectHeroAdjutantSmallDialog:init(layerNum,params)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acDresshat_v2.plist")
    
    self.layerNum = layerNum
    local selectOkCallBack = params.callBack
    self.adjIdTb = params.adjIdTb
    self.dialogWidth = params.dialogWidth
    self.dialogHeight = params.dialogHeight
    local titleParams = params.titleParams

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("ac_fgql_tab1_lb5"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local descLb = GetTTFLabelWrap(getlocal("ac_fgql_tab1_lb6",{titleParams}),G_getLS(22,18),CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(20, self.dialogHeight - 50)
    descLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(descLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-60-100 - descLb:getContentSize().height))
    contentBg:setPosition(ccp(self.dialogWidth/2, 100))
    self.bgLayer:addChild(contentBg)
    contentBg:setTag(2)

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
        -- local id = self.myTouchSp:getTag()
        -- local valueNum = tonumber(string.format("%.2f", self.slider:getValue()))
        acFgqlVoApi:chooseSocket( self.myTouchSp,selectOkCallBack )
        -- if selectOkCallBack then
        --     selectOkCallBack(id, num)
        -- end
        self:close()
    end
    local sureItem = GetButtonItem("ac_common_btn5.png", "ac_common_btn6.png", "ac_common_btn6.png", sureHandler, 2, getlocal("ok"), G_getLS(26,20))
    sureItem:setAnchorPoint(ccp(0.5, 0.5))
    sureItem:setPosition(self.dialogWidth/2, 50)
    -- sureItem:setScale(0.8)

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
    bottomForbidSp:setPosition(self.dialogWidth/2,185)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    -- sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    return self.dialogLayer
    -- self:show()
end

--设置对话框里的tableView
function selectHeroAdjutantSmallDialog:initTableView()
    self.cellWidth = self.dialogWidth-10
    self.cellHeight = G_getLS(200,210)
    self.cellNum = SizeOfTable(self.adjIdTb)
    self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local contentBg = tolua.cast(self.bgLayer:getChildByTag(2),"LuaCCScale9Sprite")

    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, contentBg:getContentSize().height-5), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 20))
    self.tv:setPosition(ccp(5, 108))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function selectHeroAdjutantSmallDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local num = (idx+1)*self.oneRowNum
        if num>SizeOfTable(self.adjIdTb) then
            num = SizeOfTable(self.adjIdTb)-idx*self.oneRowNum
        else
            num = self.oneRowNum
        end
        local gap1 = 10  --与前面的间距
        local gap2 = (self.cellWidth-gap1*2)/self.oneRowNum--与下一个位置差距
        local iconScale = 0.6
        for i=1,num do
            local index = idx*self.oneRowNum+i

            local function showHeroDetil( object, name, tag )
                self.myTouchSp = tag
                if self.tv then
                    local recordPoint = self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
                heroAdjutantVoApi:showInfoSmallDialog(self.layerNum+1, {self.adjIdTb[index],nil,nil,nil,nil,nil,true})
            end
            local heroIcon = heroAdjutantVoApi:getAdjutantIcon(self.adjIdTb[index], nil, nil, showHeroDetil, nil)
            heroIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
            heroIcon:setAnchorPoint(ccp(0,1))
            heroIcon:setPosition(ccp( gap1+gap2*(i-1) ,self.cellHeight-10))
            heroIcon:setScale(iconScale)
            cell:addChild(heroIcon)
            heroIcon:setTag(index)

            local showNumLb = GetTTFLabelWrap(getlocal("ac_qgjz_lb1",{heroAdjutantVoApi:getAdjutantNum(self.adjIdTb[index])}),G_getLS(22,18),CCSizeMake(heroIcon:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            showNumLb:setAnchorPoint(ccp(0.5,1))
            showNumLb:setPosition(ccp(heroIcon:getContentSize().width/2,-5))
            showNumLb:setScale(1/iconScale)
            -- showNumLb:setColor(G_ColorYellow)
            heroIcon:addChild(showNumLb)

            if index == self.myTouchSp then
                local selectBg = CCSprite:createWithSpriteFrameName("acFgql_selectBg.png")
                selectBg:setAnchorPoint(ccp(0.5,0.5))
                selectBg:setPosition(ccp(heroIcon:getContentSize().width/2,heroIcon:getContentSize().height/2))
                heroIcon:addChild(selectBg)
                selectBg:setScale(heroIcon:getContentSize().width/selectBg:getContentSize().width)

                local signIcon = CCSprite:createWithSpriteFrameName("acDresshat_sign.png")
                signIcon:setAnchorPoint(ccp(1,0))
                signIcon:setPosition(ccp(heroIcon:getContentSize().width,10))
                heroIcon:addChild(signIcon)
                signIcon:setScale(1/iconScale)
            end
        end
        



        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function selectHeroAdjutantSmallDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acDresshat_v2.plist")
    self.dialogWidth = nil
    self.dialogHeight = nil
    
    self.myTouchSp = nil 
    self.keyTable = nil 
    self.adjIdTb = nil 
    self.troopNum = nil 
    self.defaulNum = nil 

    self.cellNum = nil
    self.oneRowNum = nil
    self.shipIconTb = nil
end
