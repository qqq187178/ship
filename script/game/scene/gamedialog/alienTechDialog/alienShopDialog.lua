
alienShopDialog=commonDialog:new()

function alienShopDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.refreshTime = base.serverTime + 86400
    nc.refreshTimeLb = nil
    nc.buyRefreshTimesLb = nil
    nc.shopTb = {}
    nc.tv = nil

    G_ap("boatImage/mainUi/activity/acMonthlysign")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("serverWar/serverWar2.plist")
	return nc
end

function alienShopDialog:resetTab()
	for k,v in pairs(self.allTabs) do
		v:setEnabled(false)
		v:setVisible(false)
		v:setPosition(ccp(9999,9999))
	end
	self.panelLineBg:setVisible(false) 
end

function alienShopDialog:doUserHandler()

	-- 助手提示语背景
	local girlDescBg = LuaCCScale9Sprite:createWithSpriteFrameName("alien_shop_cell_bg.png",CCRect(25, 44, 1, 1),function ()end)
    girlDescBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,180))
    girlDescBg:setAnchorPoint(ccp(0.5,1))
    girlDescBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-110))
    self.bgLayer:addChild(girlDescBg,1)
    -- 小助手
    local girlImg = CCSprite:createWithSpriteFrameName("GuideCharacter.png")
	girlImg:setScale((girlDescBg:getContentSize().height+20)/girlImg:getContentSize().height)
	girlImg:setAnchorPoint(ccp(0,0))
	girlImg:setPosition(ccp(-20,5))
	girlDescBg:addChild(girlImg,1)
	-- 提示文字
	local descLb=GetTTFLabelWrap(getlocal("alien_shop_guide_prompt"),G_t4,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(ccp(girlImg:getContentSize().width-100,girlDescBg:getContentSize().height/2))
    girlDescBg:addChild(descLb,1)
    -- 提示按钮
    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        local tabColor ={}
        local td=smallDialog:new()
        tabStr = {"\n",getlocal("alien_shop_info_prompt_4"),"\n",getlocal("alien_shop_info_prompt_3"),"\n",getlocal("alien_shop_info_prompt_2"),"\n",getlocal("alien_shop_info_prompt_1"),"\n"}
        tabColor = {nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo)
    infoItem:setScale(0.85)
    infoItem:setAnchorPoint(ccp(1,1))
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(girlDescBg:getContentSize().width-5,girlDescBg:getContentSize().height))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    girlDescBg:addChild(infoBtn,1)

    -- 刷新按钮背景
	local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function ()end)
    bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,110))
    bottomBg:setAnchorPoint(ccp(0.5,0))
    bottomBg:setOpacity(0)
    bottomBg:setPosition(ccp(G_VisibleSizeWidth/2,25))
    self.bgLayer:addChild(bottomBg,1)
    
    -- 剩余购买刷新次数
    self.buyRefreshTimesLb=GetTTFLabelWrap(getlocal("alien_shop_buy_refresh_times"),G_t4,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.buyRefreshTimesLb:setAnchorPoint(ccp(0,0))
    self.buyRefreshTimesLb:setPosition(ccp(20,bottomBg:getContentSize().height/2+5))
    bottomBg:addChild(self.buyRefreshTimesLb,1)

    -- 下次刷新时间文字
    local refreshTime = GetTimeStrForFleetSlot(alienTechVoApi:getAutoRefreshLeftTime())
    self.refreshTimeLb=GetTTFLabelWrap(getlocal("expeditionRefreshTime",{refreshTime}),G_t11,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.refreshTimeLb:setAnchorPoint(ccp(0,1))
    self.refreshTimeLb:setPosition(ccp(20,bottomBg:getContentSize().height/2-5))
    bottomBg:addChild(self.refreshTimeLb,1)

    -- 刷新按钮 flag参数为空，则是点击按钮触发，花费钻石刷新数据，否则为普通请求，只有点天0点才会刷新
    local function onRefresh()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
        local function refreshFunc()
            self:refresh(2)
        end
        -- 当前vip等级的购买刷新次数
        local allBuyTimes = alienShopCfg.refreshCount4Vip[playerVoApi:getVipLevel()+1]
        -- 已经购买刷新的次数
        local hasBuyTimes = alienTechVoApi:getShopBuyRefreshTimes()
        -- 此次需要花费的钻石
        local gemCost = alienShopCfg.refresh[hasBuyTimes + 1]
        if allBuyTimes-hasBuyTimes<=0 then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alien_shop_buy_refresh_end"),nil,self.layerNum+1)
        else
            local function buyRefreshHandler()
                if playerVoApi:getGems()>=gemCost then
                    refreshFunc()
                else
                    GemsNotEnoughDialog(nil,nil,gemCost-playerVoApi:getGems(),self.layerNum+1,gemCost)
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyRefreshHandler,getlocal("dialog_title_prompt"),getlocal("alien_shop_buy_refresh_prompt",{gemCost}),nil,self.layerNum+1)
	    end
    end
	local refreshItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onRefresh,nil,getlocal("dailyTaskFlush"),G_t8)
	local refreshBtn=CCMenu:createWithItem(refreshItem)
	refreshBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	refreshBtn:setPosition(bottomBg:getContentSize().width-100,bottomBg:getContentSize().height/2)
	bottomBg:addChild(refreshBtn,1)

    local function refreshListener(event,data)
        self:refresh()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alienShop.refresh",refreshListener)
end

function alienShopDialog:refresh(flag)
    local action = flag or 1 -- action为2时，手动购买刷新
    local function refreshFunc(fn,data)
        self.shopTb = alienTechVoApi:getAlienShopData()
        -- 前端扣除钻石
        if action==2 and alienTechVoApi:getShopBuyRefreshTimes()>0 then
            local lastCostGems = alienShopCfg.refresh[alienTechVoApi:getShopBuyRefreshTimes()]
            playerVoApi:setGems(playerVoApi:getGems() - lastCostGems)
        end
        -- 刷新剩余次数label 
        if self.buyRefreshTimesLb then
            print("剩余购买刷新次数",alienShopCfg.refreshCount4Vip[playerVoApi:getVipLevel()+1],alienTechVoApi:getShopBuyRefreshTimes())
            local leftTimes = alienShopCfg.refreshCount4Vip[playerVoApi:getVipLevel()+1]-alienTechVoApi:getShopBuyRefreshTimes()
            leftTimes = leftTimes<0 and 0 or leftTimes
            self.buyRefreshTimesLb:setString(getlocal("alien_shop_buy_refresh_times",{leftTimes}))
        end
        -- 刷新
        if self.tv then
            self.tv:reloadData()
        end
    end
    alienTechVoApi:requestAlienShopData(action,refreshFunc)
end

function alienShopDialog:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-30,G_VisibleSizeHeight-443),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(15,145))
    self.tv:setMaxDisToBottomOrTop(0)
    self.bgLayer:addChild(self.tv,1)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    -- 初始化手动刷新
    self:refresh()
end

function alienShopDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local num = SizeOfTable(self.shopTb)
        num = math.ceil(num/2)
        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(G_VisibleSizeWidth-30,170)
        if G_VisibleSizeHeight>=1136 then
            tmpSize=CCSizeMake(G_VisibleSizeWidth-30,185)
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = G_VisibleSizeWidth-30
        local cellHeight = 165

        for index=(idx*2+1),(idx*2+2) do
            if self.shopTb[index] then
                local shelfData = self.shopTb[index]

                local function cellClick(hd,fn,idx)
                end
                local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("alien_shop_cell_bg.png",CCRect(25, 44, 1, 1),cellClick)
                backSprie:setContentSize(CCSizeMake((cellWidth-10)/2,cellHeight))
                backSprie:ignoreAnchorPointForPosition(false)
                backSprie:setIsSallow(false)
                backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                if index%2==0 then
                    backSprie:setAnchorPoint(ccp(1,0.5))
                    backSprie:setPosition(ccp(cellWidth,cellHeight/2))
                else
                    backSprie:setAnchorPoint(ccp(0,0.5))
                    backSprie:setPosition(ccp(0,cellHeight/2))
                end
                cell:addChild(backSprie,1)

                -- 货品icon
                local propIcon=shelfData.pic
                -- 货品名称
                local namestr=shelfData.name
                -- 货品数量*倍率
                local numStr=shelfData.num*shelfData.rate
                -- 货品的key去掉首字母
                local priceTypeId = RemoveFirstChar(shelfData.priceType)

                local propSp=CCSprite:createWithSpriteFrameName(propIcon)
                local iconScale = 80/propSp:getContentSize().width
                propSp:setScale(iconScale)
                propSp:setAnchorPoint(ccp(0,0.5))
                propSp:setPosition(ccp(13,backSprie:getContentSize().height-13-propSp:getContentSize().height/2*iconScale))
                backSprie:addChild(propSp,1)

                local fontSize = 23
                if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                    fontSize = 20
                end
                -- 名称
                local lbName=GetTTFLabelWrap(namestr,G_t11,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                lbName:setAnchorPoint(ccp(0,1))
                lbName:setPosition(ccp(propSp:getPositionX()+propSp:getContentSize().width*iconScale+7,propSp:getPositionY()+propSp:getContentSize().height*iconScale/2))
                -- lbName:setColor(G_ColorYellowPro)
                backSprie:addChild(lbName,2)
                
                -- 数量
                local pointLb=GetTTFLabel("x"..numStr,G_t11)
                pointLb:setAnchorPoint(ccp(0,0))
                pointLb:setPosition(ccp(lbName:getPositionX(),propSp:getPositionY()-propSp:getContentSize().height*iconScale/2))
                backSprie:addChild(pointLb)

                if shelfData.rate>1 then
                    -- 倍数背景
                    local multipleSp = CCSprite:createWithSpriteFrameName("monthlysignFreeVip.png")
                    multipleSp:setAnchorPoint(ccp(0,1))
                    multipleSp:setPosition(ccp(0,cellHeight-2))
                    backSprie:addChild(multipleSp,1)

                    -- 倍数lb
                    local numLb=GetBMLabel((shelfData.rate*100).."%",G_FontAlliance)
                    numLb:setScale(0.18)
                    numLb:setAnchorPoint(ccp(0.5,0.5))
                    numLb:setPosition(ccp(multipleSp:getContentSize().width/3,multipleSp:getContentSize().height*2/3))
                    numLb:setRotation(-43)
                    multipleSp:addChild(numLb,1)
                end

                -- 价格
                local moneyNum = tonumber(shelfData.price)
                -- 兑换方法
                local function exchange()
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function buycallback()
                            local function callback(fn,data)
                                self.shopTb = alienTechVoApi:getAlienShopData()
                                if self.tv then
                                    self.tv:reloadData()
                                end
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{namestr.."x"..numStr}),28)
                            end
                            alienTechVoApi:requestAlienShopData(3,callback,index,shelfData.shelfIndex)
                        end
                        local moneyStr
                        if shelfData.priceType=="gems" then

                            local addStr=""
                            if G_getCurChoseLanguage()=="en" then
                                addStr=" "
                            end
                            moneyStr = moneyNum..addStr..getlocal("gem")
                        else
                            moneyStr = FormatNumber(moneyNum)
                            moneyStr = moneyStr..getlocal("alien_tech_res_name_"..priceTypeId)
                        end
                        local function buyHandler()
                            if shelfData.priceType=="gems" then
                                if playerVoApi:getGems()>=moneyNum then
                                    buycallback()
                                else
                                    GemsNotEnoughDialog(nil,nil,moneyNum-playerVoApi:getGems(),self.layerNum+1,moneyNum)
                                end
                            else
                                local hasResNum = alienTechVoApi:getAlienResByType(shelfData.priceType)
                                print("hasResNum",priceTypeId,hasResNum,moneyNum)
                                if hasResNum>=moneyNum then
                                    buycallback()
                                else
                                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("resourcelimit"),nil,self.layerNum+1)
                                end
                            end
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyHandler,getlocal("dialog_title_prompt"),getlocal("alien_shop_buy_shelf_prompt",{moneyStr,(numStr.." "..namestr)}),nil,self.layerNum+1)
                    end
                end
                local exchangeItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",exchange)
                exchangeItem:setAnchorPoint(ccp(0.5,0))
                exchangeItem:setScaleY(0.7)
                local exchangeBtn=CCMenu:createWithItem(exchangeItem)
                exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
                exchangeBtn:setPosition(ccp(backSprie:getContentSize().width/2,10))
                backSprie:addChild(exchangeBtn,1)

                local moneyPicStr
                local moneyShowStr 
                if shelfData.priceType=="gems" then
                    moneyPicStr = "IconGold.png"
                    moneyShowStr = moneyNum
                else
                    moneyShowStr = FormatNumber(moneyNum)
                    moneyPicStr = "alien_mines"..priceTypeId.."_"..priceTypeId..".png"
                end

                -- 货币数label
                local moneyLb = GetTTFLabel(moneyShowStr,25)
                moneyLb:setAnchorPoint(ccp(1,0.5))
                -- 货币图标
                local moneySp = CCSprite:createWithSpriteFrameName(moneyPicStr)
                moneySp:setScale(1.3)
                moneySp:setAnchorPoint(ccp(0,0.5))

                local moneyBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,1,1),function () end)
                moneyBg:setContentSize(CCSizeMake(moneyLb:getContentSize().width+moneySp:getContentSize().width+9,moneySp:getContentSize().height))
                moneyBg:setAnchorPoint(ccp(0.5,0.5))
                moneyBg:setPosition(getCenterPoint(exchangeItem))
                moneyBg:setOpacity(0)
                moneyBg:setScaleY(1/0.7)
                exchangeItem:addChild(moneyBg,1)

                moneyLb:setPosition(ccp(moneyBg:getContentSize().width,moneyBg:getContentSize().height/2))
                moneyBg:addChild(moneyLb,1)

                moneySp:setPosition(ccp(0,moneyBg:getContentSize().height/2))
                moneyBg:addChild(moneySp,1)

                if shelfData.status~=0 then 
                    exchangeItem:setEnabled(false)
                    local function touchLuaSpr( ... )
                    end
                    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",  CCRect(10, 10, 1, 1),touchLuaSpr)
                    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
                    local rect=CCSizeMake(backSprie:getContentSize().width,backSprie:getContentSize().height)
                    touchDialogBg:setContentSize(rect)
                    touchDialogBg:setOpacity(150)
                    touchDialogBg:setPosition(getCenterPoint(backSprie))
                    backSprie:addChild(touchDialogBg,3)

                    local unlockDesc=GetTTFLabelWrap(getlocal("soldOut"),G_t11,CCSizeMake(  G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    unlockDesc:setColor(G_ColorRed)
                    unlockDesc:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2+25))
                    backSprie:addChild(unlockDesc,5)
          
                    local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_title_bg.png",CCRect(38 , 20, 1, 1),function ()end)
                    titleBg:setContentSize(CCSizeMake(cellWidth/2-20,unlockDesc:getContentSize().height+15))
                    titleBg:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2+25))
                    backSprie:addChild(titleBg,4)
                end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
             return 0
        else
             return 1
        end
    end
end

function alienShopDialog:resetForbidLayer()

end

function alienShopDialog:tabClick(idx)

end

function alienShopDialog:getDataByType(type)

end

function alienShopDialog:switchTab(type)

end

function alienShopDialog:tick()
    if self.refreshTimeLb then
        local refreshTime = GetTimeStrForFleetSlot(alienTechVoApi:getAutoRefreshLeftTime())
        self.refreshTimeLb:setString(getlocal("expeditionRefreshTime",{refreshTime}))
    end
end

function alienShopDialog:dispose()
	
	self.refreshTime = nil
    self.refreshTimeLb = nil
    self.buyRefreshTimesLb = nil
    self.shopTb = nil
    self.tv = nil
    eventDispatcher:removeEventListener("alienShop.refresh",self.refreshListener)

    G_rp("boatImage/mainUi/activity/acMonthlysign")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("serverWar/serverWar2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("serverWar/serverWar2.pvr.ccz")
end