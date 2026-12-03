acNszbTab2 = commonDialog:new()
function acNszbTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acNszbTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acNszbTab2:initTableView()
    self.cfg=acNszbVoApi:getShopListCfgForShow()
    local tvH = G_VisibleSizeHeight-380
    local hadNumLb = GetTTFLabel("",G_getLS(20,18))
    hadNumLb:setAnchorPoint(ccp(0,0.5))
    hadNumLb:setPosition(ccp(240,tvH + 25))
    self.bgLayer:addChild(hadNumLb)
    hadNumLb:setTag(51)
    
    local costIcon = CCSprite:createWithSpriteFrameName("acNszb_pointIcon.png")
    costIcon:setScale(50/math.max(costIcon:getContentSize().width,costIcon:getContentSize().height))
    costIcon:setAnchorPoint(ccp(0.5,0.5))
    costIcon:setPosition(ccp(hadNumLb:getPositionX() +  hadNumLb:getContentSize().width + 30, hadNumLb:getPositionY()))
    self.bgLayer:addChild(costIcon)
    costIcon:setTag(52)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth,tvH - 20), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 20)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acNszbTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        if self.cfg then
            return 1
        end
        return 0
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, 260 * math.ceil(SizeOfTable(self.cfg)/3))
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local cellX,cellY = G_VisibleSizeWidth * 0.5 - 210, 260 *  math.ceil(SizeOfTable(self.cfg)/3) - 130
        for i=1,SizeOfTable(self.cfg) do
            self:initCell(i,cell,cellX,cellY)
            if i % 3  == 0 then
                cellX = G_VisibleSizeWidth * 0.5 - 210
                cellY = cellY - 260
            else
                cellX = cellX + 210
            end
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


function acNszbTab2:initCell(index,cell,cellX,cellY)
    local sIndex=self.cfg[index]
    local info = acNszbVoApi:getShopCfgByIndex(sIndex)

    local backSprie = CCSprite:createWithSpriteFrameName("acNszb_itemBg.png")
    backSprie:setAnchorPoint(ccp(0.5, 0.5))
    backSprie:setPosition(cellX,cellY)
    cell:addChild(backSprie)

    local bgW,bgH = backSprie:getContentSize().width,backSprie:getContentSize().height

    local iconSize = 100
    local fontSize = G_getLS(20,18)

    local rewardItem = FormatItem(info.r)[1]
    local function checkTvScroll()
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            return true
        else
            return false
        end
    end
    -- print("~~~~~~~~~~奖励显示： ", rewardItem.pic)
    -- G_dayin(rewardItem)
    local rewardSp,scale=G_getItemIcon(rewardItem,iconSize,true,self.layerNum,checkTvScroll)
    rewardSp:setAnchorPoint(ccp(0.5,0.5))
    rewardSp:setPosition(ccp(bgW * 0.5,bgH - iconSize * 0.5 - 10))
    backSprie:addChild(rewardSp)
    rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
    -- G_addRectFlicker(rewardSp,1.4,1.4)

    local numLb=GetTTFLabel("x"..FormatNumber(rewardItem.num),25/scale)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setTag(88)
    numLb:setPosition(rewardSp:getContentSize().width-5,5)
    rewardSp:addChild(numLb)

    if rewardItem.type == "p" then
        G_showPropDetail2(rewardItem.key, rewardSp, nil, nil, self.layerNum, 88)
    end
    
    
    local function buyFun(tag,object)
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.cfg then
                local sIndex=self.cfg[tag]
                local info = acNszbVoApi:getShopCfgByIndex(sIndex)
                local maxBuyNum = info.limit  - acNszbVoApi:getShopTimesByIndex(sIndex)
                if maxBuyNum > 0 then
                    local buyItem = FormatItem(info.r)[1]
                    local function sureToBuy(buyNum)
                        local totalCost = info.price * buyNum
                        -- 货币不足
                        if playerVoApi:getGems()<totalCost then
                            GemsNotEnoughDialog(nil,nil,totalCost-playerVoApi:getGems(),self.layerNum+2,totalCost)
                            do return end
                        end

                        local function buyCallBack()
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{buyItem.name}),30)
                            playerVoApi:setGems(playerVoApi:getGems()-totalCost)
                            self:updateUI()
                        end
                        acNszbVoApi:buyShop(sIndex,buyNum,buyCallBack)
                    end
                    local costTb = {}
                    costTb["gem"] = info.price
                    smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,buyItem,costTb,sureToBuy,maxBuyNum)
                end
            end
        end
    end
    local buyItem=GetButtonItem("acNszb_btn.png","acNszb_btnDown.png","acNszb_btnDown.png",buyFun,index,getlocal("buy"),G_getLS(20,18))
    buyItem:setAnchorPoint(ccp(0.5,0.5))
    local buyMenu=CCMenu:createWithItem(buyItem)
    buyMenu:setPosition(bgW * 0.5,30)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyMenu)
    
    
    if info.limit and info.limit > 0 then
        local num = acNszbVoApi:getShopTimesByIndex(sIndex)
        local timesLb=GetTTFLabelWrap(getlocal("ac_nszb_shop_canBuy",{num,info.limit}),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        timesLb:setAnchorPoint(ccp(0.5,0.5))
        timesLb:setPosition(bgW*0.5,bgH - iconSize - 25)
        backSprie:addChild(timesLb)

        if num >= info.limit then--无购买次数
            -- timesLb:setColor(G_ColorRed)
            buyItem:setEnabled(false)
        end
    end
    
    local pointIcon = CCSprite:createWithSpriteFrameName("acNszb_pointIcon.png")
    if pointIcon then
        pointIcon:setScale(40/math.max(pointIcon:getContentSize().width,pointIcon:getContentSize().height))
        pointIcon:setAnchorPoint(ccp(0.5,0.5))
        pointIcon:setPosition(ccp(30,bgH - iconSize - 50))
        -- pointIcon:setPosition(ccp(buyMenu:getPositionX()-20,buyMenu:getPositionY()+buyItem:getContentSize().height*0.5+55))
        backSprie:addChild(pointIcon) 
    end
    local rebate = acNszbVoApi:getPointRebate()
    local pointNumLb = GetTTFLabel(math.floor(info.score * rebate),fontSize)
    pointNumLb:setAnchorPoint(ccp(0,0.5))
    pointNumLb:setPosition(ccp(pointIcon:getPositionX()+20,pointIcon:getPositionY()))
    backSprie:addChild(pointNumLb)
    if rebate > 1 then
        pointNumLb:setColor(G_ownedColor)
        -- local addNumLb = GetTTFLabel("+"..math.floor(info.score * (rebate - 1)),fontSize)
        -- addNumLb:setAnchorPoint(ccp(0,0.5))
        -- addNumLb:setPosition(ccp(pointNumLb:getPositionX()+pointNumLb:getContentSize().width,pointIcon:getPositionY()))
        -- backSprie:addChild(addNumLb)
    end

    
    local costIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    if costIcon then
        costIcon:setScale(40/math.max(costIcon:getContentSize().width,costIcon:getContentSize().height))
        costIcon:setAnchorPoint(ccp(0.5,0.5))
        costIcon:setPosition(ccp(bgW * 0.5 + 15,pointIcon:getPositionY()))
        -- costIcon:setPosition(ccp(buyMenu:getPositionX()-20,buyMenu:getPositionY()+buyItem:getContentSize().height*0.5+30))
        backSprie:addChild(costIcon) 
    end
    local costNumLb = GetTTFLabel(tostring(info.price),fontSize)
    costNumLb:setAnchorPoint(ccp(0,0.5))
    costNumLb:setPosition(ccp(costIcon:getPositionX()+20,costIcon:getPositionY()))
    backSprie:addChild(costNumLb)
end

function acNszbTab2:updateUI()
    if self.bgLayer then
        local hadNumLb = tolua.cast(self.bgLayer:getChildByTag(51),"CCLabelTTF")
        if hadNumLb then
            local pNum=acNszbVoApi:getPointNum()
            hadNumLb:setString(getlocal("ac_nszb_point",{pNum}))
            local costIcon = tolua.cast(self.bgLayer:getChildByTag(52),"CCSprite")
            if costIcon then
                costIcon:setPositionX(hadNumLb:getPositionX() + hadNumLb:getContentSize().width + 30)
            end
        end
    end
    if self.tv then
        self.cfg=acNszbVoApi:getShopListCfgForShow()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acNszbTab2:dispose()
    self.cfg = nil
    self.parent = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
