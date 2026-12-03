-- 海兵方阵 商店兑换选择界面
armorMatrixSelectSmallDialog=smallDialog:new()
function armorMatrixSelectSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 550
    nc.dialogHeight = 630

    G_ap("public/allianceDomain/allianceDomainImage2")
    return nc
end

function armorMatrixSelectSmallDialog:init(layerNum,callback,parent,showList,shopCfg,topDescStr)

    self.layerNum=layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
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
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("armorMatrix_select"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
    dialogBg:addChild(titleLb)

    --下部分
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-330))
    contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight-150))
    self.bgLayer:addChild(contentBg)

    local selectNum = shopCfg.costNum
    -- 已经选择的方阵key
    local selectTb = {}
    
    local topDescLb = GetTTFLabelWrap(topDescStr,G_t5,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    topDescLb:setAnchorPoint(ccp(0,1))
    topDescLb:setPosition(ccp(20,self.dialogHeight-60))
    dialogBg:addChild(topDescLb)

    local selectNumLb = GetTTFLabelWrap("",G_t5,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    selectNumLb:setAnchorPoint(ccp(0,1))
    selectNumLb:setPosition(topDescLb:getPositionX(),topDescLb:getPositionY()-topDescLb:getContentSize().height-20)
    dialogBg:addChild(selectNumLb)

    local getExpLb = GetTTFLabelWrap(getlocal("armorMatrix_select_get_exp",{FormatNumber(0)}),G_t5,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    getExpLb:setAnchorPoint(ccp(0.5,1))
    getExpLb:setPosition(self.dialogWidth/2,contentBg:getPositionY()-contentBg:getContentSize().height-20)
    getExpLb:setColor(G_ColorGreen)
    dialogBg:addChild(getExpLb)

    local function refreshHandler()
        if selectNumLb then
            local num = SizeOfTable(selectTb)
            selectNumLb:setString(getlocal("choosed")..": "..num.."/"..selectNum)
        end
        if getExpLb then
            local exp = 0
            for k,v in pairs(selectTb) do
                local mid,lv = armorMatrixVoApi:getMidAndLevelById(k)
                exp = exp + armorMatrixVoApi:getExpForShopBuy(mid,lv)
            end
            getExpLb:setString(getlocal("armorMatrix_select_get_exp",{FormatNumber(exp)}))
        end
    end
    refreshHandler()

    -- 所有方阵精灵
    local allArmorSpTb = {}

    local cellWidth = contentBg:getContentSize().width
    local cellHeight = 115
    local cellNum = SizeOfTable(showList)
    local oneRow = 4
    cellNum = math.ceil(cellNum/4)

    local iconPosXTb = G_getIconSequencePosx(2,cellWidth/oneRow,cellWidth/2,oneRow)

    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function clickHandler(tag1,tag2,tag3)
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    local mKey = "m"..tag3
                    local iconBgSp = allArmorSpTb[mKey]
                    if iconBgSp then
                        if selectTb[mKey]==true then
                            iconBgSp:setOpacity(255)

                            local iconSp = tolua.cast(iconBgSp:getChildByTag(111),"CCSprite")
                            if iconSp then
                                iconSp:setOpacity(255)
                            end

                            local flagSp = tolua.cast(iconBgSp:getChildByTag(110),"CCSprite")
                            if flagSp then
                                flagSp:setVisible(false)
                            end

                            selectTb[mKey] = nil
                        else

                            if SizeOfTable(selectTb)>=selectNum then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_select_prompt_1"),28)
                                do return end
                            end

                            iconBgSp:setOpacity(150)

                            local iconSp = tolua.cast(iconBgSp:getChildByTag(111),"CCSprite")
                            if iconSp then
                                iconSp:setOpacity(150)
                            end

                            local flagSp = tolua.cast(iconBgSp:getChildByTag(110),"CCSprite")
                            if flagSp then
                                flagSp:setVisible(true)
                            end

                            selectTb[mKey] = true
                        end  

                        refreshHandler()
                    end
                end
            end

            -- 一行显示多个
            for k=1,oneRow,1 do
                local armorIdx = idx*oneRow+k
                local mKey = showList[armorIdx]
                if mKey then
                    local mid,lv = armorMatrixVoApi:getMidAndLevelById(mKey)
                    if mid then

                        local iconBgSp = armorMatrixVoApi:getArmorMatrixIcon(mid,100,100,clickHandler,lv)
                        iconBgSp:setPosition(iconPosXTb[k],cellHeight/2)
                        iconBgSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        iconBgSp:setTag(tonumber(RemoveFirstChar(mKey)))
                        cell:addChild(iconBgSp)

                        local flagSp=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
                        flagSp:setPosition(getCenterPoint(iconBgSp))
                        flagSp:setTag(110)
                        flagSp:setVisible(false)
                        iconBgSp:addChild(flagSp)

                        allArmorSpTb[mKey] = iconBgSp

                    end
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
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(contentBg:getContentSize().width,contentBg:getContentSize().height-16),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,8))
    listTv:setMaxDisToBottomOrTop(80)
    contentBg:addChild(listTv)

    if cellNum<=0 then
        local noRankLb = GetTTFLabelWrap(getlocal("armorMatrix_select_prompt_3"),23,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
        noRankLb:setAnchorPoint(ccp(0.5,0.5))
        noRankLb:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height/2)
        noRankLb:setColor(G_ColorGreen)
        contentBg:addChild(noRankLb)
    end

    local priceSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    priceSp:setAnchorPoint(ccp(1,0.5))
    priceSp:setPosition(dialogBg:getContentSize().width/2-5,100)
    priceSp:setScale(35/priceSp:getContentSize().height)
    dialogBg:addChild(priceSp)

    local costGemsLb = GetTTFLabel(shopCfg.costGem,25)
    costGemsLb:setAnchorPoint(ccp(0,0.5))
    costGemsLb:setPosition(dialogBg:getContentSize().width/2+5,priceSp:getPositionY())
    dialogBg:addChild(costGemsLb)
    local gemEnough = true
    if playerVoApi:getGems()<shopCfg.costGem then
        gemEnough = false
        costGemsLb:setColor(G_ColorRed)
    end

    local function buyHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if SizeOfTable(selectTb)<selectNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_select_prompt_2"),28)
            do return end
        end
        if gemEnough==false then
            GemsNotEnoughDialog(nil,nil,shopCfg.costGem-playerVoApi:getGems(),self.layerNum+2,shopCfg.costGem)
            do return end
        end
        if callback then
            local retTb = {}
            for k,v in pairs(selectTb) do
                if v==true then
                    table.insert(retTb,k)
                end
            end
            callback(retTb)
        end
        self:close()
    end
    local buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",buyHandler,nil,getlocal("code_gift"),26)
    buyItem:setAnchorPoint(ccp(0.5,0.5))
    buyItem:setPosition(self.dialogWidth/2,45)
    buyItem:setScale(0.8)

    local btnMenu=CCMenu:createWithItem(buyItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    dialogBg:addChild(btnMenu)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function armorMatrixSelectSmallDialog:tick()
end

function armorMatrixSelectSmallDialog:dispose()

    self = nil

    G_rp("public/allianceDomain/allianceDomainImage2")

end




