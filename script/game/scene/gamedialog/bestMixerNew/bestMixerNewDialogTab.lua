-- 极品融合器 三个页签通用面板 三个页签大部分内容相同,不同部分特殊化处理
bestMixerNewDialogTab={}

function bestMixerNewDialogTab:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    
	return nc
end

function bestMixerNewDialogTab:init(layerNum,parent,params)
	self.layerNum=layerNum
	self.parent=parent
    self.params=params

    if self.params.tabType == 2 then
        G_ap("public/bestMixer/bestMixerActionImage")
    end

    self.bgLayer=CCLayer:create()
    self:initContent()
	return self.bgLayer
end

function bestMixerNewDialogTab:initContent()

    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-79))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/bestMixer/bestMixer_topBg"..self.params.tabType..".png")
    jpgBgSp:setAnchorPoint(ccp(0.5,1))
    jpgBgSp:setPosition(self.contentBg:getContentSize().width/2,self.contentBg:getContentSize().height)
    self.contentBg:addChild(jpgBgSp)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    self:initTabContent()

    self:initCoin()

    self:initPropTab()

    if self.params.tabType == 1 or self.params.tabType == 3 then
        local function refreshListener(event,data)
            if self.bgLayer and tolua.cast(self.bgLayer,"CCLayer") then
                if data and data.propType then
                    self:refreshTv(data.propType)
                end
            end
        end
        self.refreshListener=refreshListener
        eventDispatcher:addEventListener("bestMixerNew.shop.refresh"..self.params.tabType,refreshListener)
    end
end

-- 初始化每个页签上部分独有内容
function bestMixerNewDialogTab:initTabContent()
    if self.params.tabType == 1 then -- 显示文字

        local descLb = GetTTFLabelWrap(getlocal("newBestMixer_tab1Desc"),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setPosition(G_VisibleSizeWidth/2,self.contentBg:getContentSize().height-170)
        self.contentBg:addChild(descLb,3)

        G_addInfoBtn(self.contentBg, self.layerNum, ccp(self.contentBg:getContentSize().width-70,self.contentBg:getContentSize().height-100), 7, "newBestMixer_tab1_info", {anchorCcp=ccp(0.5,0.5), touchNum=9})

        local function clickLog()
            bestMixerNewVoApi:showBuyLogSmallDialog(self.layerNum+1,self)
        end

        G_addBtn(self.contentBg, self.layerNum, ccp(G_VisibleSizeWidth-70,self.contentBg:getContentSize().height-225), nil, "adj_icon_record.png", "adj_icon_record.png", clickLog, {touchNum=6,anchorCcp=ccp(0.5,1),childNum=4})

    elseif self.params.tabType == 2 then -- 显示特效

        G_addOneEff(self.contentBg, ccp(self.contentBg:getContentSize().width*0.5, self.contentBg:getContentSize().height-212), 10, "bm_tab2_action", {scale = 2, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})

    elseif self.params.tabType == 3 then -- 显示本周特惠商品

        local weekHotPropCfg = bestMixerNewVoApi:getWeekHotPropCfg()
        if weekHotPropCfg then

            local item = FormatItem(weekHotPropCfg.getP)[1]

            local iconSp,iconScale = G_getItemIcon(item,self.iconHeight,true,self.layerNum,nil,nil,nil,nil,nil,true,self.iconHeight)
            iconSp:setPosition(175,self.contentBg:getContentSize().height-190)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-6)
            self.contentBg:addChild(iconSp)
            
            local nameLb = GetTTFLabelWrap(getlocal("newBestMixer_hotPropName",{item.name}),G_getLS(20,16),CCSizeMake(290,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(iconSp:getPositionX()-150,iconSp:getPositionY()-iconSp:getContentSize().height*iconScale/2-20)
            self.contentBg:addChild(nameLb)

            local createLb = GetTTFLabel(getlocal("newBestMixer_hotPropCreate",{weekHotPropCfg.discountFund}),G_getLS(20,16))
            createLb:setAnchorPoint(ccp(0,1))
            createLb:setPosition(nameLb:getPositionX(),nameLb:getPositionY()-nameLb:getContentSize().height-15)
            self.contentBg:addChild(createLb)

            local allianceMoneySp = CCSprite:createWithSpriteFrameName(bestMixerNewVoApi:getCoinPic(self.params.tabType))
            allianceMoneySp:setScale(self:getCoinIconScale())
            allianceMoneySp:setAnchorPoint(ccp(0,0.5))
            allianceMoneySp:setPosition(createLb:getPositionX()+createLb:getContentSize().width+5,createLb:getPositionY()-createLb:getContentSize().height/2)
            self.contentBg:addChild(allianceMoneySp)

            local priceLb = GetTTFLabel(getlocal("newBestMixer_hotPropPrice",{weekHotPropCfg.discountCoin}),G_getLS(20,16))
            priceLb:setAnchorPoint(ccp(0,1))
            priceLb:setPosition(nameLb:getPositionX(),createLb:getPositionY()-createLb:getContentSize().height-15)
            self.contentBg:addChild(priceLb)

            local coinSp = CCSprite:createWithSpriteFrameName(bestMixerNewVoApi:getCoinPic())
            coinSp:setScale(self:getCoinIconScale())
            coinSp:setAnchorPoint(ccp(0,0.5))
            coinSp:setPosition(priceLb:getPositionX()+priceLb:getContentSize().width+10,priceLb:getPositionY()-priceLb:getContentSize().height/2)
            self.contentBg:addChild(coinSp)
        end

        G_addInfoBtn(self.contentBg, self.layerNum, ccp(self.contentBg:getContentSize().width-15,self.contentBg:getContentSize().height-100), 7, "newBestMixer_tab3_info", {anchorCcp=ccp(1,0.5), touchNum=9})
    end
end

function bestMixerNewDialogTab:getCoinIconScale()
    return 0.4
end

function bestMixerNewDialogTab:tick()
    if self.params.tabType == 1 or self.params.tabType == 2 then
        self:initCoin()
    end
end

function bestMixerNewDialogTab:initCoin()

    if self.coinSp == nil then
        self.coinSp = CCSprite:createWithSpriteFrameName(bestMixerNewVoApi:getCoinPic(self.params.tabType))
        self.coinSp:setScale(self:getCoinIconScale())
        self.coinSp:setPosition(G_VisibleSizeWidth/2-100,self.contentBg:getContentSize().height-90)
        self.contentBg:addChild(self.coinSp)
    end

    if self.coinNumLb == nil then
        self.coinNumLb = GetTTFLabel(bestMixerNewVoApi:getCoinNameStr(self.params.tabType)..getlocal("armyUniform_maohao")..self:getCoinNum(),G_t5)
        self.coinNumLb:setAnchorPoint(ccp(0,0.5))
        self.coinNumLb:setPosition(self.coinSp:getPositionX()+self.coinSp:getContentSize().width*self.coinSp:getScale()/2+5,self.coinSp:getPositionY())
        self.contentBg:addChild(self.coinNumLb)
    else
        self.coinNumLb:setString(bestMixerNewVoApi:getCoinNameStr(self.params.tabType)..getlocal("armyUniform_maohao")..self:getCoinNum())
    end
end

function bestMixerNewDialogTab:getCoinNum()
    if self.params.tabType == 3 then
        return allianceVoApi:getAlliancePoint()
    else
        return bestMixerNewVoApi:getCoinNum()
    end
end

function bestMixerNewDialogTab:initTabPropertyTable()
    -- 所有页签包含的道具数据
    self.tabPropList = bestMixerNewVoApi:getPropTabList(self.params.tabType)
    self.tabItemTb = {} -- 每个类型对应的页签按钮
    self.tabLayerTb = {} -- 每个类型对应的layer
    self.tabTvTb = {}   --  每个类型对应的tableview
    self.tabTvNumTb = {} -- 每个类型对应的tableView行数
    self.propTabSelectIdx = 1 -- 当前选中的道具类型

    self.oneRowNum = 3 -- tableview一行显示几个道具
    self.tvBgWidth = G_VisibleSizeWidth - 20 -- tableview行宽
    -- tableview的显示高度
    self.tvBgHeight = self.startPosY - 80 - 15
    self.cellWidth = self.tvBgWidth/self.oneRowNum
    self.cellHeight = 230 -- tableView行高
    self.iconHeight = 80
    -- tableview里cell的posX集合
    self.cellPosXTb = G_getIconSequencePosx(2,self.cellWidth,self.tvBgWidth/2,self.oneRowNum)
end

function bestMixerNewDialogTab:initPropTab()

    self.startPosY = self.contentBg:getContentSize().height - 300
    if self.params.tabType == 2 then
        self.startPosY = self.contentBg:getContentSize().height - 400
    elseif self.params.tabType == 3 then
        self.startPosY = self.contentBg:getContentSize().height - 400
    end

    if self.propTabNode~=nil then
        self.propTabNode:removeFromParentAndCleanup(true)
        self.propTabNode = nil
    end

    self.propTabNode = CCNode:create()
    self.propTabNode:setPosition(0, 0)
    self.contentBg:addChild(self.propTabNode)

    self:initTabPropertyTable()
    local tabNum = SizeOfTable(self.tabPropList)
    local posXTb = G_getIconSequencePosx(2,(G_VisibleSizeWidth-40)/tabNum,G_VisibleSizeWidth/2,tabNum)
    local tabMenu = CCMenu:create()
    tabMenu:setPosition(0,0)
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.propTabNode:addChild(tabMenu)

    local function clickTabHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:propTabClick(tag)
    end
    for k, v in pairs(self.tabPropList) do
        local tabItem = GetButtonItem("bm_tab_"..self:getTabPicId(k).."1.png","bm_tab_"..self:getTabPicId(k).."2.png","bm_tab_"..self:getTabPicId(k).."2.png",clickTabHandler,nil,nil,nil,nil,nil,nil,nil,true)
        tabItem:setPosition(posXTb[k],self.startPosY-tabItem:getContentSize().height/2)
        tabMenu:addChild(tabItem)
        tabItem:setTag(k)
        if k == self.propTabSelectIdx then
            tabItem:setEnabled(false)
        end
        table.insert(self.tabItemTb,tabItem)
    end
    
    self:initTabLayer(self.propTabSelectIdx)
end

function bestMixerNewDialogTab:propTabClick(tag)
    for k,v in pairs(self.tabItemTb) do
        if v:getTag()==tag then
            v:setEnabled(false)
            self.propTabSelectIdx=tag
        else
            v:setEnabled(true)
        end
    end
    self:initTabLayer(tag)
    for k,v in pairs(self.tabLayerTb) do
        if k==tag then
            v:setPositionX(0)
            v:setVisible(true)
        else
            v:setPositionX(-99999)
            v:setVisible(false)
        end
    end
end

function bestMixerNewDialogTab:getTabPicId(id)
    if self.params.tabType == 1 or self.params.tabType == 3 then
        local cfg = bestMixerNewVoApi:getConfig("exchangeShopType")
        return cfg[id]
    else
        return id
    end
    
end

function bestMixerNewDialogTab:initTabLayer(propType)

    if self.tabLayerTb[propType] == nil then

        local layer = CCLayer:create()
        layer:setPosition(0,0)
        self.propTabNode:addChild(layer)
        self.tabLayerTb[propType] = layer

        self.tabTvNumTb[propType] = math.ceil(SizeOfTable(self.tabPropList[propType])/self.oneRowNum)
        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,self.tvBgHeight),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        tv:setPosition(10,15)
        layer:addChild(tv)
        tv:setMaxDisToBottomOrTop(80)
        self.tabTvTb[propType] = tv

        local forbidTopSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        forbidTopSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        forbidTopSp:setAnchorPoint(ccp(0,0))
        forbidTopSp:setPosition(0,tv:getPositionY()+self.tvBgHeight)
        forbidTopSp:setTouchPriority(-(self.layerNum-1)*20-5)
        forbidTopSp:setVisible(false)
        layer:addChild(forbidTopSp,-1)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function bestMixerNewDialogTab:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tabTvNumTb[self.propTabSelectIdx]
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(self.tvBgWidth,self.cellHeight)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

        for index = 1, self.oneRowNum, 1 do

            local cellIdx = self.oneRowNum * idx + index
            local cellData = self.tabPropList[self.propTabSelectIdx][cellIdx]

            if cellData then

                local item = FormatItem(cellData.getP)[1]

                local function clickCellBg(p1,p2,tag)
                    if self.tabTvTb[self.propTabSelectIdx] and self.tabTvTb[self.propTabSelectIdx]:getScrollEnable()==true and self.tabTvTb[self.propTabSelectIdx]:getIsScrolled()==false then
                        if self:getPropNum(cellData) <= 0 and self.params.tabType == 3 then
                            do return end
                        end
                        local function buyCallBack()
                            self:initCoin()
                        end
                        self:showShopBuySmallDialog(buyCallBack,item,cellData)
                    end
                end

                local cellBg = LuaCCSprite:createWithSpriteFrameName(bestMixerNewVoApi:getCellBgPic(self.propTabSelectIdx, cellIdx, self.params.tabType),clickCellBg)
                cellBg:setPosition(self.cellPosXTb[index], self.cellHeight/2)
                cellBg:setTouchPriority(-(self.layerNum-1)*20-3)
                cellBg:setTag(cellIdx)
                cell:addChild(cellBg)

                local bgWidth = cellBg:getContentSize().width
                local bgHeight = cellBg:getContentSize().height

                local nameLb=GetTTFLabelWrap(item.name,G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5,1))
                nameLb:setPosition(bgWidth/2,bgHeight-5)
                cellBg:addChild(nameLb)

                local function checkTvScroll()
                    if self.tabTvTb[self.propTabSelectIdx] and self.tabTvTb[self.propTabSelectIdx]:getScrollEnable() == true and self.tabTvTb[self.propTabSelectIdx]:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                local iconSp,iconScale = G_getItemIcon(item,self.iconHeight,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,nil,self.iconHeight)
                iconSp:setPosition(bgWidth/2,bgHeight/2+10)
                cellBg:addChild(iconSp)

                if self.params.tabType == 3 and bestMixerNewVoApi:checkShowHelpFlag(self.propTabSelectIdx, cellData.index) == true then
                    local flagSp = CCSprite:createWithSpriteFrameName("bm_help_flag.png")
                    flagSp:setAnchorPoint(ccp(0,0))
                    flagSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2*iconScale-15, iconSp:getPositionY()+iconSp:getContentSize().height/2*iconScale-15)
                    cellBg:addChild(flagSp)
                end

                if cellData.limit then
                    local num1,num2 = self:getPropNum(cellData)
                    local leftNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{num1,num2}),20)
                    leftNumLb:setAnchorPoint(ccp(0.5,1))
                    leftNumLb:setPosition(bgWidth/2,iconSp:getPositionY() - self.iconHeight/2 - 5)
                    cellBg:addChild(leftNumLb)

                    if num1 <= 0 then -- 显示未补充
                        local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
                        blackBg:setContentSize(CCSizeMake(cellBg:getContentSize().width,cellBg:getContentSize().height))
                        blackBg:setAnchorPoint(ccp(0,0))
                        blackBg:setPosition(0,0)
                        blackBg:setOpacity(127)
                        cellBg:addChild(blackBg,10)

                        local noneLb = GetTTFLabelWrap(getlocal("newBestMixer_none"),G_getLS(20,16),CCSizeMake(125,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        noneLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
                        noneLb:setColor(G_ColorWhite)
                        blackBg:addChild(noneLb,3)

                        local fontBgSp = CCSprite:createWithSpriteFrameName("bm_status_bg2.png")
                        fontBgSp:setPosition(noneLb:getPositionX(),noneLb:getPositionY())
                        if noneLb:getContentSize().height > fontBgSp:getContentSize().height then
                            fontBgSp:setScaleY((noneLb:getContentSize().height+5)/fontBgSp:getContentSize().height)
                        end
                        blackBg:addChild(fontBgSp,2)
                    end
                elseif self.params.tabType == 2 then
                    local leftNumLb = GetTTFLabelWrap(getlocal("aiTroops_lb27",{bestMixerNewVoApi:getCanSalePropNum(self.propTabSelectIdx, item)}),G_getLS(20,16),CCSizeMake(bgWidth-15,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    leftNumLb:setAnchorPoint(ccp(0.5,1))
                    leftNumLb:setPosition(bgWidth/2,iconSp:getPositionY() - self.iconHeight/2 - 5)
                    cellBg:addChild(leftNumLb)
                end

                local costSp = CCSprite:createWithSpriteFrameName(bestMixerNewVoApi:getCoinPic(self.params.tabType))
                costSp:setAnchorPoint(ccp(1,0.5))
                costSp:setScale(self:getCoinIconScale())
                costSp:setPosition(bgWidth/2-2,30)
                cellBg:addChild(costSp)

                local propPrice = bestMixerNewVoApi:getPrice(self.params.tabType,self.propTabSelectIdx,cellData)
                local costNumLb = GetTTFLabel(propPrice,20)
                costNumLb:setAnchorPoint(ccp(0,0.5))
                costNumLb:setPosition(bgWidth/2+2,costSp:getPositionY())
                cellBg:addChild(costNumLb)
                if self.params.tabType ~= 2 and propPrice > self:getCoinNum() then
                    costNumLb:setColor(G_notOwnedColor)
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

function bestMixerNewDialogTab:refreshTv(propType)
    if self.tabTvTb and self.tabTvTb[propType] then
        self:propTabClick(propType)
        local recordPoint = self.tabTvTb[propType]:getRecordPoint()
        self.tabTvTb[propType]:reloadData()
        self.tabTvTb[propType]:recoverToRecordPoint(recordPoint)
    end
end

function bestMixerNewDialogTab:getPropNum(cellData)
    local curNum, maxNum = 0, 0
    if self.params.tabType == 1 then
        curNum = bestMixerNewVoApi:getPropLeftNum(self.propTabSelectIdx, cellData.index)
        maxNum = bestMixerNewVoApi:getPropSetNum(self.propTabSelectIdx, cellData.index)
    elseif self.params.tabType == 3 then
        curNum = bestMixerNewVoApi:getPropAddNum(self.propTabSelectIdx, cellData.index)
        maxNum = cellData.limit
    end
    return curNum, maxNum
end

function bestMixerNewDialogTab:getSelectMaxNum(item,cellData)
    local leftNum = self.params.tabType == 2 and 0 or self:getPropNum(cellData)
    if self.params.tabType == 1 then
        local num = math.floor(self:getCoinNum() / bestMixerNewVoApi:getPrice(self.params.tabType,self.propTabSelectIdx,cellData))
        return math.min(leftNum, num)
    elseif self.params.tabType == 2 then
        return bestMixerNewVoApi:getCanSalePropNum(self.propTabSelectIdx, item)
    elseif self.params.tabType == 3 then
        local num = math.floor(self:getCoinNum() / bestMixerNewVoApi:getPrice(self.params.tabType,self.propTabSelectIdx,cellData))
        return math.min(leftNum, num)
    end
end

function bestMixerNewDialogTab:operateHandler(selectNum,callBack,item,cellData)
    if selectNum > 0 then
        local function buyCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if self.params.tabType == 3 then -- 军团资金手动扣除
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                    allianceVoApi:changeAlliancePoint(0-bestMixerNewVoApi:getPrice(self.params.tabType,self.propTabSelectIdx,cellData)*selectNum)
                    self:refreshTv(self.propTabSelectIdx)
                    -- 上架货品后需要刷新第一页的商店
                    eventDispatcher:dispatchEvent("bestMixerNew.shop.refresh1",{propType=self.propTabSelectIdx})
                    if callBack then
                        callBack()
                    end
                elseif self.params.tabType == 1 then -- 显示获得兑换的道具
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                    FormatItem2(cellData.getP,true,true,selectNum)
                    self:refreshTv(self.propTabSelectIdx)
                    if callBack then
                        callBack()
                    end
                elseif self.params.tabType == 2 then -- 显示融合特效

                    bestMixerNewVoApi:syncModuleData(sData)

                    -- 播放特效期间,屏蔽一切触摸点击
                    local fobidTouchSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 1, 1),function()end)
                    fobidTouchSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
                    fobidTouchSp:setAnchorPoint(ccp(0,0))
                    fobidTouchSp:setPosition(0,0)
                    fobidTouchSp:setVisible(false)
                    fobidTouchSp:setTouchPriority(-999)
                    self.contentBg:addChild(fobidTouchSp,100)

                    local function actionEndCallBack()
                        if sData.data.getcoins then -- 获得代币
                            local reward = { bestMixerNewVoApi:getCoinFormatItem(sData.data.getcoins) }
                            G_showRewardTip(reward,true)
                        end
                        if fobidTouchSp then
                            fobidTouchSp:removeFromParentAndCleanup(true)
                            fobidTouchSp = nil
                        end
                        if callBack then
                            callBack()
                        end
                    end
                    self:showSaleActionEffect(actionEndCallBack)
                end
                -- G_dadian2("crossDrill_shop_"..item.key,selectNum)
            end
        end
        if self.params.tabType == 1 then
            socketHelper:newBestMixerBuy(buyCallBack,self.propTabSelectIdx,cellData.index,selectNum,bestMixerNewVoApi:getPrice(self.params.tabType,self.propTabSelectIdx,cellData)*selectNum)
        elseif self.params.tabType == 2 then
            local function confirmHandler( ... )
                socketHelper:newBestMixerSale(buyCallBack,self.propTabSelectIdx,cellData.index,selectNum)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("newBestMixer_salePrompt"),nil,self.layerNum+1)
        elseif self.params.tabType == 3 then
            socketHelper:newBestMixerAddProp(buyCallBack,self.propTabSelectIdx,cellData.index,selectNum,bestMixerNewVoApi:getPrice(self.params.tabType,self.propTabSelectIdx,cellData)*selectNum)
        end
    end
end

function bestMixerNewDialogTab:showShopBuySmallDialog(callBack,item,cellData)
    if self.params.tabType == 1 then
        local dataTb = {}
        local function confirmHandler()
            if dataTb.noneProp == true then -- 求助
                bestMixerNewVoApi:needHelp(nil,self.propTabSelectIdx,cellData.index)
                bestMixerNewVoApi:sendHelpMessage(item.name)
            else
                self:operateHandler(1,callBack,item,cellData)
            end
        end
        dataTb.handler = confirmHandler
        if self:getPropNum(cellData) < 1 then
            dataTb.noneProp = true
        end
        dataTb.cellData = cellData
        dataTb.cellData.propTypeIdx = self.propTabSelectIdx
        bestMixerNewVoApi:showBuySmallDialog(self.layerNum+1,self,nil,dataTb)
    else

        local function showDialog()
            local function selectCallBack(selectNum)
                self:operateHandler(selectNum,callBack,item,cellData)
            end

            local params = {} -- newSmall的基础参数
            params.layerNum = self.layerNum + 1
            params.titleStr = getlocal("newBestMixer_btnName"..self.params.tabType)
            params.width = 540
            params.height = self.params.tabType == 2 and 545 or 480
            params.jpgBg = true

            params.dataTb = {} -- newSmall的特殊处理参数
            params.dataTb.selectCallBack = selectCallBack
            params.dataTb.item = item
            params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("newBestMixer_btnName"..self.params.tabType)}
            params.dataTb.selectMax = self:getSelectMaxNum(item,cellData)
            params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
            if self.params.tabType == 3 then
                params.dataTb.bmHelpPropParams = {self.propTabSelectIdx, cellData.index}
                local showHelpFlag, helpList = bestMixerNewVoApi:checkShowBestMixerHelp(params.dataTb.bmHelpPropParams)
                if showHelpFlag then
                    params.height = params.height + bestMixerNewVoApi:getHelpInfoHeight(helpList)
                end
                params.dataTb.costItem = { pic = bestMixerNewVoApi:getCoinPic(self.params.tabType), num = bestMixerNewVoApi:getPrice(self.params.tabType,self.propTabSelectIdx,cellData), scale = self:getCoinIconScale()}
            elseif self.params.tabType == 2 then
                local pic = bestMixerNewVoApi:getCoinPic(self.params.tabType)
                local num = bestMixerNewVoApi:getPrice(self.params.tabType,self.propTabSelectIdx,cellData)
                params.dataTb.reward = { itemList={{pic=pic, num=num}}, iconHeight = 40, title = getlocal("newBestMixer_saleGet"), }
            end
            G_showSelectNumNewSD(params)
        end
        
        if self.params.tabType == 3 then
            bestMixerNewVoApi:getHelpInfo(showDialog,self.propTabSelectIdx,cellData.index)
        elseif self.params.tabType == 2 then
            bestMixerNewVoApi:getModuleData(self.propTabSelectIdx, showDialog)
        else
            showDialog()
        end
    end
end

function bestMixerNewDialogTab:showSaleActionEffect(callBack)
    local function actionEndCallBack()
        if callBack then
            callBack()
        end
    end
    G_addOneEff(self.contentBg, ccp(self.contentBg:getContentSize().width*0.5, self.contentBg:getContentSize().height-212), 12, "bm_tab2_effect", {scale = 2, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=actionEndCallBack})
end

function bestMixerNewDialogTab:initTableView()

end

function bestMixerNewDialogTab:dispose()

    if self.params.tabType == 1 or self.params.tabType == 3 then
        eventDispatcher:removeEventListener("bestMixerNew.shop.refresh"..self.params.tabType,self.refreshListener)
    elseif self.params.tabType == 2 then
        G_rp("public/bestMixer/bestMixerActionImage")
    end

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
	end
    self.bgLayer = nil

    G_rj("public/bestMixer/bestMixer_topBg"..self.params.tabType..".png")
    
    self = nil
end
