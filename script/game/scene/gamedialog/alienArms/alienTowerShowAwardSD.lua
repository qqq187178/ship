
-- 异能塔 奖励展示
alienTowerShowAwardSD=smallDialog:new()
function alienTowerShowAwardSD:new(armsId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 650

    return nc
end

function alienTowerShowAwardSD:init(layerNum,parent)

    self.layerNum=layerNum

    local cellHeight = 150
    self.dialogHeight = 55 + cellHeight*3.5 + 120 + 20
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268,50,1,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-8,self.dialogHeight-closeBtnItem:getContentSize().height-8))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("tender_preview"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local confirmItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",close,nil,getlocal("confirm"),27)
    confirmItem:setAnchorPoint(ccp(0.5,0.5))
    confirmItem:setScale(0.85)
    confirmItem:setPosition(ccp(self.dialogWidth/2,60))

    local btnMenu=CCMenu:createWithItem(confirmItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(ccp(0,0))
    self.bgLayer:addChild(btnMenu)

    self:refreshContent()

    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    topforbidSp:setTouchPriority(-(layerNum-1)*20-5)
    topforbidSp:setAnchorPoint(ccp(0.5,0))
    topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topforbidSp:setPosition(self.dialogWidth/2,self.dialogHeight-55)

    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    bottomforbidSp:setTouchPriority(-(layerNum-1)*20-5)
    bottomforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomforbidSp:setAnchorPoint(ccp(0.5,1))
    bottomforbidSp:setPosition(self.dialogWidth/2,120)
    dialogBg:addChild(topforbidSp)
    dialogBg:addChild(bottomforbidSp)
    bottomforbidSp:setVisible(false)
    topforbidSp:setVisible(false)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function alienTowerShowAwardSD:refreshContent()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-120-55))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-55))
    self.bgLayer:addChild(self.blackBg)

    local posX = 20
    local iconHeight = 70
    local cellWidth = self.blackBg:getContentSize().width
    local cellHeight = 150
    local rewardList = alienArmsVoApi:getHasRewardLayer()
    local cellNum = SizeOfTable(rewardList)
    
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local index = idx + 1
            local rewardLayer = rewardList[index]
            if rewardLayer then

                local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(20, 20, 10, 10),function()end)
                backSprie:setContentSize(CCSizeMake(cellWidth,cellHeight))
                backSprie:setAnchorPoint(ccp(0.5,0.5))
                backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                backSprie:setPosition(cellWidth/2,cellHeight/2)
                backSprie:setOpacity(0)
                cell:addChild(backSprie,1)

                local titleBgSp = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
                titleBgSp:setAnchorPoint(ccp(0.5,0))
                titleBgSp:setPosition(cellWidth/2,5)
                titleBgSp:setScaleX(1.1)
                backSprie:addChild(titleBgSp,1)

                local layerLb  = GetTTFLabelWrap(getlocal("alienTower_rush_layer",{rewardLayer}),G_t5,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                layerLb:setAnchorPoint(ccp(0,1))
                layerLb:setPosition(posX,backSprie:getContentSize().height-10)
                backSprie:addChild(layerLb,3)
                    
                local itemData = {}
                local towerCfg = alienArmsCfg.tower[rewardLayer]
                local itemMap = {}
                -- 先添加三个免费宝箱
                for k,v in pairs(towerCfg) do
                    if v.gift then
                        local awardTb = FormatItem(v.gift)
                        for kk,vv in pairs(awardTb) do
                            if itemMap[vv.key]==nil then
                                table.insert(itemData,vv)
                                itemMap[vv.key] = #itemData
                            end
                        end
                    end
                end
                -- 再添加三个付费宝箱
                for k,v in pairs(towerCfg) do
                    if v.treasure then
                        local awardTb = FormatItem(v.treasure)
                        for kk,vv in pairs(awardTb) do
                            if itemMap[vv.key]==nil then
                                table.insert(itemData,vv)
                                itemMap[vv.key] = #itemData
                            end
                        end
                    end
                end

                local function  showDisplayDialog(param1,param2,tag)
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        alienArmsVoApi:showRandomReward(self.layerNum+1,itemData[tag])
                    end
                end
                local posXTb = G_getIconSequencePosx(1,iconHeight+20,20+iconHeight/2,#itemData)
                local function addItemIconHandler(item,itemIdx)
                    local iconSp = G_getItemIcon(item,iconHeight)
                    iconSp:setAnchorPoint(ccp(0.5,0.5))
                    iconSp:setPosition(posXTb[itemIdx],29+iconHeight/2)
                    backSprie:addChild(iconSp,3)

                    local borderSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)
                    borderSp:setTouchPriority(-(self.layerNum-1)*20-3)
                    borderSp:setScale(iconHeight/borderSp:getContentSize().width)
                    borderSp:setAnchorPoint(ccp(0.5,0.5))
                    borderSp:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
                    borderSp:setTag(itemIdx)
                    borderSp:setVisible(false)
                    backSprie:addChild(borderSp,4)
                end
                for k,v in pairs(itemData) do
                    addItemIconHandler(v,k)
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
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.blackBg:getContentSize().width,self.blackBg:getContentSize().height-20),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,10))
    listTv:setPosition(0,8)
    listTv:setMaxDisToBottomOrTop(80)
    self.blackBg:addChild(listTv)

end

function alienTowerShowAwardSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end




