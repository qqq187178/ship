acFgqlTab2=commonDialog:new()

function acFgqlTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acFgqlTab2:init(layerNum,parent)

    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.oneRowNum = 3

    self:initTableView()
    return self.bgLayer
end

function acFgqlTab2:initTableView()
    local vo = acFgqlVoApi:getAcVo()
    acFgqlVoApi:addTimeDes(self.bgLayer, "fgql_tab2", self.layerNum, 2 , vo.st , vo.et , nil , {sy = G_VisibleSizeHeight - 85})

    local function nilFunction()
    end
    local lineBg=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),nilFunction)
    lineBg:setAnchorPoint(ccp(0.5,1))
    lineBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height-248))
    lineBg:setContentSize(CCSizeMake(613,G_VisibleSizeHeight-260-18))
    self.bgLayer:addChild(lineBg)

    self.height = G_VisibleSizeHeight - 248

    local boxIcon = CCSprite:createWithSpriteFrameName("acFgql_giftIcon.png")
    boxIcon:setAnchorPoint(ccp(1,1))
    boxIcon:setPosition(ccp(G_VisibleSizeWidth/2-10,self.height))
    boxIcon:setScale(0.4)
    self.bgLayer:addChild(boxIcon)

    local prop2NumLb = GetTTFLabel(acFgqlVoApi:getProp2Num( ),22)
    prop2NumLb:setAnchorPoint(ccp(0,1))
    prop2NumLb:setPosition(ccp(G_VisibleSizeWidth/2,self.height-8))
    prop2NumLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(prop2NumLb)

    self.prop2NumLb = prop2NumLb

    local shopList = acFgqlVoApi:getShopList( )
    self.tvH=220
    self.tvLen=math.ceil((#shopList)/self.oneRowNum)
    self.cellWidth = G_VisibleSizeWidth-40
    self.cellHeight = 220
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth,self.height- prop2NumLb:getContentSize().height -40), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(20, 30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acFgqlTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvLen
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local shopList = acFgqlVoApi:getShopList( )
        local num = (idx+1)*self.oneRowNum
        if num>SizeOfTable(shopList) then
            num = SizeOfTable(shopList)-idx*self.oneRowNum
        else
            num = self.oneRowNum
        end
        local gap1 = 10  --与前面的间距
        local gap2 = (self.cellWidth-gap1*2)/self.oneRowNum--与下一个位置差距
        for i=1,num do
            local index = idx*self.oneRowNum+i
            local shopListEach = shopList[index]
            local limitNum = shopListEach.limit
            local costProp = shopListEach.cost
            local rewardTb = shopListEach.r
            local shopBuyNumTb = acFgqlVoApi:getShopBuyNumTb()
            local shopBuyNum = 0
            if shopBuyNumTb[index] then
                shopBuyNum = shopBuyNumTb[index]
            end

            local cellBg = CCSprite:createWithSpriteFrameName("acGejpt_bg.png")
            cellBg:setAnchorPoint(ccp(0,1))
            cellBg:setPosition(ccp( gap1+gap2*(i-1) ,self.cellHeight-10))
            cell:addChild(cellBg)

            local iconSize = 70
            if rewardTb then
                for k,v in pairs(FormatItem(rewardTb,nil,true)) do
                    local icon = G_getItemIcon(v,iconSize,true,self.layerNum+1,nil)
                    icon:setTouchPriority(-(self.layerNum-1)*20-2)
                    cellBg:addChild(icon)
                    icon:setAnchorPoint(ccp(0.5,1))
                    icon:setPosition(ccp(cellBg:getContentSize().width/2,cellBg:getContentSize().height-10))
                    local scale=iconSize/icon:getContentSize().width


                    local numLabel=GetTTFLabel("x"..FormatNumber(v.num),22)
                    numLabel:setAnchorPoint(ccp(1,0))
                    numLabel:setPosition(icon:getContentSize().width-5, 5)
                    numLabel:setScale(1/scale)
                    icon:addChild(numLabel,1)
                end
            end

            local limitLb = GetTTFLabel(getlocal("super_weapon_challenge_troops_schedule",{shopBuyNum,limitNum}),22)
            limitLb:setAnchorPoint(ccp(0.5,0))
            limitLb:setPosition(ccp(cellBg:getContentSize().width/2,90))
            cellBg:addChild(limitLb)

            local function callBack()
                PlayEffect(audioCfg.mouseClick)

                if shopBuyNum>=limitNum then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_fgql_tab2_lb1"),30)
                    do return end
                end

                if costProp>(acFgqlVoApi:getProp2Num( )) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
                    do return end
                end

                local function callback( num )
                    local buyNum = num

                    local function callbackBuy()
                        if self.tv then
                            local recordPoint = self.tv:getRecordPoint()
                            self.tv:reloadData()
                            self.tv:recoverToRecordPoint(recordPoint)
                        end
                        self:refreshUI()
                    end
                    local type = 2
                    acFgqlVoApi:buySocket( type,index,buyNum,callbackBuy )
                end

                require "luascript/script/game/scene/gamedialog/activityAndNote/bulkPurchaseSmallDialog"
                local td = bulkPurchaseSmallDialog:new()
                local maxNum = limitNum-shopBuyNum
                local maxNum1 = math.floor(acFgqlVoApi:getProp2Num( )/costProp)
                local finalMaxNum = math.min(maxNum,maxNum1)
                local params = {
                    callBack = callback,
                    maxNum = finalMaxNum,
                    minNum = 1,
                    dialogWidth = 600,
                    dialogHeight = 400,
                    titleStr1 = getlocal("ac_fgql_tab2_lb2"),
                    fontSize1 = 23,
                    titleStr2 = nil,
                    fontSize2 = nil,
                    btnStr = getlocal("confirm"),
                    smallTitleStr = getlocal("ac_fgql_tab2_lb3"),
                    tipStr = getlocal("ac_fgql_tab2_lb4"),
                }
                local dialog = td:init(self.layerNum+1,params)
                sceneGame:addChild(dialog, self.layerNum+1)
            end
            local btnScale = 1
            local buyItem = GetButtonItem("ac_common_btn13.png", "ac_common_btn14.png", "ac_common_btn14.png", callBack, 2, getlocal("code_gift"), G_getLS(24,20))
            buyItem:setAnchorPoint(ccp(0.5, 0))
            buyItem:setScale(btnScale)
            local buyBtn = CCMenu:createWithItem(buyItem)
            buyBtn:setPosition(ccp(cellBg:getContentSize().width/2, 10))
            buyBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
            cellBg:addChild(buyBtn)

            local buyCostLb = GetTTFLabel(costProp,22)
            buyCostLb:setAnchorPoint(ccp(0,0))
            buyCostLb:setPosition(ccp(cellBg:getContentSize().width/2-10,buyItem:getContentSize().height*btnScale+buyBtn:getPositionY()))
            cellBg:addChild(buyCostLb)
            buyCostLb:setColor(G_ColorYellowPro)

            local boxIcon = CCSprite:createWithSpriteFrameName("acFgql_giftIcon.png")
            boxIcon:setAnchorPoint(ccp(1,0))
            boxIcon:setPosition(ccp(buyCostLb:getPositionX()-5,buyCostLb:getPositionY()-7))
            boxIcon:setScale(0.4)
            cellBg:addChild(boxIcon)

        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acFgqlTab2:refreshUI( )
    if tolua.cast(self.prop2NumLb,"CCLabelTTF") then
        self.prop2NumLb:setString(acFgqlVoApi:getProp2Num( ))
    end
end

function acFgqlTab2:updateUI()
    local acVo = acFgqlVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
          
        elseif self ~= nil and self.tv ~= nil then
          
        end
    end
end

function acFgqlTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
