-- require "luascript/script/componet/tankInfoDialog"

rewardShowSmallDialog = smallDialog:new()
function rewardShowSmallDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = nil
    nc.dialogHeight = nil

    return nc
end

function rewardShowSmallDialog:init(layerNum,params)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acDresshat_v2.plist")
    
    self.layerNum = layerNum
    local selectOkCallBack = params.callBack
    self.rewardTb = params.rewardTb
    self.needRechargeTb = params.needRechargeTb
    self.dialogWidth = params.dialogWidth
    self.dialogHeight = params.dialogHeight
    local titleParams = params.titleParams

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"), G_getLS(26,24),true)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 45)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-60-135 - titleLb:getContentSize().height))
    contentBg:setPosition(ccp(self.dialogWidth/2, 135))
    contentBg:setOpacity(0)
    self.bgLayer:addChild(contentBg)
    contentBg:setTag(2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    -- local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close)
    -- closeBtnItem:setAnchorPoint(ccp(1, 1))
    -- closeBtnItem:setPosition(self.dialogWidth - 3, self.dialogHeight+2)

    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        -- if self.myTouchSp == nil then
        --     self:close()
        --     do return end
        -- end
        -- local id = self.myTouchSp:getTag()
        -- local valueNum = tonumber(string.format("%.2f", self.slider:getValue()))
        -- acFgqlVoApi:chooseSocket( self.myTouchSp,selectOkCallBack )
        -- if selectOkCallBack then
        --     selectOkCallBack(id, num)
        -- end
        self:close()
    end
    local sureItem = GetButtonItem("ac_common_btn5.png", "ac_common_btn6.png", "ac_common_btn6.png", sureHandler, 2, getlocal("ok"), 26)
    sureItem:setAnchorPoint(ccp(0.5, 0))
    local sureBtn = CCMenu:createWithItem(sureItem)
    sureBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 11)
    sureBtn:setPosition(self.dialogWidth/2, 20)
    -- sureItem:setScale(0.8)

    -- local closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.bgLayer:addChild(sureBtn)

    local descLb = GetTTFLabelWrap(getlocal("ac_aiyf_lb2",{titleParams}),G_getLS(22,18),CCSizeMake(self.dialogWidth/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(0.5,0))
    descLb:setPosition(self.dialogWidth/2, sureItem:getContentSize().height+sureBtn:getPositionY()+10)
    descLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(descLb, 2)
    -- closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    -- closeBtn:setPosition(0, 0)
    -- self.bgLayer:addChild(closeBtn)

    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0))
    lineSp:setScale((self.dialogWidth-100)/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.dialogWidth/2,contentBg:getPositionY()+contentBg:getContentSize().height))
    self.bgLayer:addChild(lineSp)

    self:initTableView()

    local lineSp2=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp2:setAnchorPoint(ccp(0.5,1))
    lineSp2:setScale((self.dialogWidth-100)/lineSp2:getContentSize().width)
    lineSp2:setPosition(ccp(self.dialogWidth/2,contentBg:getPositionY()))
    self.bgLayer:addChild(lineSp2)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(self.dialogWidth,80))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
    topForbidSp:setAnchorPoint(ccp(0.5, 1))
    topForbidSp:setPosition(self.dialogWidth/2,self.dialogHeight)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(self.dialogWidth,150))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 0))
    bottomForbidSp:setPosition(self.dialogWidth/2,0)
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
function rewardShowSmallDialog:initTableView()
    self.cellWidth = self.dialogWidth-10
    self.cellHeight = 150
    self.cellNum = SizeOfTable(self.rewardTb)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local contentBg = tolua.cast(self.bgLayer:getChildByTag(2),"LuaCCScale9Sprite")

    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, contentBg:getContentSize().height-5), nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 9))
    self.tv:setPosition(ccp(5, contentBg:getPositionY()+3))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function rewardShowSmallDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local titleStr = getlocal("ac_aiyf_lb5")
        if idx ~= 0 then
            titleStr = getlocal("ac_aiyf_lb6",{self.needRechargeTb[idx+1]})
        end
        local iconSize = 100
        local iconPosX = 50
        local item=FormatItem(self.rewardTb[idx+1],nil,true)
        
        -- for k,v in pairs(item) do
        --     local icon = G_getItemIcon(v,iconSize,true,self.layerNum+1,nil)
        --     icon:setTouchPriority(-(self.layerNum-1)*20-9)
        --     cell:addChild(icon)
        --     icon:setAnchorPoint(ccp(0,0.5))
        --     icon:setPosition(50,self.cellHeight/2)
        --     local scale=iconSize/icon:getContentSize().width

        --     local numLabel=GetTTFLabel("x"..FormatNumber(v.num),22)
        --     numLabel:setAnchorPoint(ccp(1,0))
        --     numLabel:setPosition(icon:getContentSize().width-5, 5)
        --     numLabel:setScale(1/scale)
        --     icon:addChild(numLabel,1)
        -- end
        
        -- local titleLb = GetTTFLabelWrap(titleStr,G_getLS(22,18),CCSizeMake(self.cellWidth-iconSize-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        -- titleLb:setAnchorPoint(ccp(0,1))
        -- titleLb:setPosition(ccp(iconSize+iconPosX+20,self.cellHeight-20))
        -- cell:addChild(titleLb)

        -- if idx ~= 0 then
        --     local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
        --     goldIcon:setAnchorPoint(ccp(0,1))
        --     goldIcon:setPosition(ccp(titleLb:getPositionX(),titleLb:getPositionY()-titleLb:getContentSize().height-10))
        --     cell:addChild(goldIcon)

        --     local gemsLb = GetTTFLabel(self.needRechargeTb[idx+1],22)
        --     gemsLb:setAnchorPoint(ccp(0,1))
        --     gemsLb:setPosition(ccp(goldIcon:getPositionX()+goldIcon:getContentSize().width,goldIcon:getPositionY()))
        --     cell:addChild(gemsLb)
        -- end
        local titleLb = GetTTFLabelWrap(titleStr,G_getLS(20,16),CCSizeMake(self.cellWidth-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        titleLb:setAnchorPoint(ccp(0,1))
        titleLb:setPosition(ccp(iconPosX,self.cellHeight-5))
        cell:addChild(titleLb)

        for k,v in pairs(item) do
            local icon = G_getItemIcon(v,iconSize,true,self.layerNum+1,nil)
            icon:setTouchPriority(-(self.layerNum-1)*20-9)
            cell:addChild(icon)
            icon:setAnchorPoint(ccp(0,1))
            icon:setPosition(50,titleLb:getPositionY()- titleLb:getContentSize().height-5)
            local scale=iconSize/icon:getContentSize().width

            local numLabel=GetTTFLabel("x"..FormatNumber(v.num),22)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-5, 5)
            numLabel:setScale(1/scale)
            icon:addChild(numLabel,1)
        end


        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function rewardShowSmallDialog:dispose()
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
