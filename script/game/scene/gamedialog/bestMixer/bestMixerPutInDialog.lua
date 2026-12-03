-- 极品融合器 投放面板
bestMixerPutInDialog=commonDialog:new()

function bestMixerPutInDialog:new(pType)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.cellNum = 0 -- tableview行数
    nc.oneRowNum = 3 -- tableview一行显示几个
    nc.tv = nil

    nc.pType = pType -- 系统类型
    nc.propList = nil

    nc.needNumLbTb = {} -- 存储所有需求数量的label
    nc.timerSpTb = {} -- 存储所有进度条
    nc.putInNumLbTb = {} -- 存储所有融合数量的label

    return nc
end

function bestMixerPutInDialog:resetTab()

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    
    self:initContent()
end

function bestMixerPutInDialog:initContent()
    
    self.propList = {}
    local cfg = bestMixerCfg.itemList
    for k,v in pairs(cfg) do
        if v.type==self.pType then
            v.key = k
            table.insert(self.propList,v)
        end
    end

    local function sortAsc(a,b)
        return a.index < b.index
    end
    table.sort(self.propList,sortAsc)

    self:refreshTv()

    local selectBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    selectBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight-300))
    selectBg:setAnchorPoint(ccp(0.5, 1))
    selectBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight-95)
    self.bgLayer:addChild(selectBg)

    local descLb = GetTTFLabelWrap(getlocal("bestMixer_put_desc",{bestMixerCfg.main.composeTime}),G_t4,CCSizeMake(selectBg:getContentSize().width-10,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,1))
    descLb:setPosition(selectBg:getContentSize().width/2, selectBg:getContentSize().height-20)
    selectBg:addChild(descLb,1)

    local bottomDescLb = GetTTFLabelWrap(getlocal("bestMixer_put_prompt_1",{bestMixerVoApi:getAchieveLimit(self.pType)}),G_t4,CCSizeMake(selectBg:getContentSize().width-10,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    bottomDescLb:setAnchorPoint(ccp(0.5,1))
    bottomDescLb:setPosition(selectBg:getContentSize().width/2, -25)
    selectBg:addChild(bottomDescLb,1)

    local function infoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr={"\n",getlocal("bestMixer_put_info_"..self.pType.."4"),getlocal("bestMixer_put_info_"..self.pType.."3"),getlocal("bestMixer_put_info_"..self.pType.."2",{bestMixerCfg.main.numLimit[self.pType]}),getlocal("bestMixer_put_info_"..self.pType.."1"),"\n"}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)--,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",infoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setScale(0.85)
    infoItem:setPosition(selectBg:getContentSize().width-10,descLb:getPositionY()-descLb:getContentSize().height/2)

    local cellMenu=CCMenu:createWithItem(infoItem)
    cellMenu:setPosition(0,0)
    cellMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    selectBg:addChild(cellMenu)

    local posX = 40
    local posY = 85
    local mixCoinSp = CCSprite:createWithSpriteFrameName("bestMixerShopIcon.png")
    mixCoinSp:setAnchorPoint(ccp(0,0.5))
    mixCoinSp:setScale(60/mixCoinSp:getContentSize().height)
    mixCoinSp:setPosition(posX,posY)
    self.bgLayer:addChild(mixCoinSp)
    
    self.myMixCoinLb = GetTTFLabelWrap(FormatNumber(bestMixerVoApi:getMyMixCoin()),G_t4,CCSizeMake(450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.myMixCoinLb:setAnchorPoint(ccp(0,0.5))
    self.myMixCoinLb:setPosition(posX+70,posY)
    self.bgLayer:addChild(self.myMixCoinLb)

    local function putInHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local lvLimit = bestMixerVoApi:getAchieveLimit(self.pType)
        if achievementVoApi:getAchievementLv()<lvLimit then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_put_prompt_1",{lvLimit}),28)
            do return end
        end
        if bestMixerVoApi:checkIsLockStatus()==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8469"),30)
            do return end
        end
        local function selectCallBack(selectTb)
            if selectTb and SizeOfTable(selectTb)>0 then
                local coinNum,keyTb = bestMixerVoApi:getCoinNumByPutIn(self.pType,selectTb)
                local function okHandler()
                    local function putInCallBack()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        for k,v in pairs(keyTb) do
                            self:refreshContent(k,2)
                        end
                    end
                    bestMixerVoApi:requestPutIn(putInCallBack,self.pType,keyTb,coinNum)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("bestMixer_put_prompt",{coinNum}),nil,self.layerNum+1)
            end
        end
        bestMixerVoApi:showSelectPropSmallDialog(self.layerNum+1,self,self.pType,selectCallBack)
    end
    local putInItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",putInHandler,nil,getlocal("addMailList"),26)
    putInItem:setAnchorPoint(ccp(1,0.5))
    putInItem:setScale(0.85)
    putInItem:setPosition(G_VisibleSizeWidth-posX,posY)

    local putInMenu=CCMenu:createWithItem(putInItem)
    putInMenu:setPosition(0,0)
    putInMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(putInMenu)

  	self:initTableView(selectBg)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,selectBg:getPositionY())
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,selectBg:getPositionY()-selectBg:getContentSize().height)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    local function refreshListener(event,data)
        if data and data.key and data.oType then
            self:refreshContent(data.key,data.oType)
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("bestMixer.putIn.refresh",refreshListener)
end

function bestMixerPutInDialog:refreshSelectShipLb()
    if self.selectShipLb then
        local taskCfg = tenderCfg.taskList[self.taskId]
        self.selectShipLb:setString(getlocal("tender_task_select_type_desc", {"", self.selectPoint, taskCfg.shipScore}))
    end
end         

function bestMixerPutInDialog:refreshTv()
    self.cellNum = SizeOfTable(self.propList)
	self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
	if self.tv then
		self.tv:reloadData()
	end
end

function bestMixerPutInDialog:initTableView(parent)
	if parent then
		-- 显示宝石
	    local function showTvCallBack(...)
	        return self:eventHandler(...)
	    end
	    local hd1 = LuaEventHandler:createHandler(showTvCallBack)
	    self.tv = LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(parent:getContentSize().width - 10, parent:getContentSize().height - 70), nil)
	    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
	    self.tv:setAnchorPoint(ccp(0,0))
	    self.tv:setPosition(ccp(5,5))
	    self.tv:setMaxDisToBottomOrTop(80)
	    parent:addChild(self.tv,1)
	end
end

function bestMixerPutInDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth-50,230)
    elseif fn=="tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellWidth = 195
        local cellHeight = 230

        local function clickHandler(param1,param2,param3)
            if self and self.tv and self.tv:getIsScrolled()==true then
                do return end
            end
            if G_checkClickEnable()==false then
                do return end
            else
                 base.setWaitTime=G_getCurDeviceMillTime()
            end
            local propData = self.propList[param3-1000]
            if propData then
                bestMixerVoApi:showItemNeedSmallDialog(self.layerNum+1,propData.key)
            end
        end
        local iconHeight = 100
        local posXTb = G_getIconSequencePosx(2,cellWidth,(G_VisibleSizeWidth-50)/2,self.oneRowNum)
        for k = 1,self.oneRowNum do
            local pIndex = idx * self.oneRowNum + k
            if self.propList[pIndex] then
                local propData = self.propList[pIndex]
                if propData then

                    local backSprie = LuaCCSprite:createWithSpriteFrameName("bm_icon_bg.png",clickHandler)
                    backSprie:setAnchorPoint(ccp(0.5,0.5))
                    backSprie:setTag(1000+pIndex)
                    backSprie:setIsSallow(false)
                    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                    backSprie:setPosition(3+cellWidth*(k-1)+cellWidth/2,cellHeight/2)
                    cell:addChild(backSprie,1)

                    local bgWidth = backSprie:getContentSize().width
                    local bgHeight = backSprie:getContentSize().height

                    local itemData = FormatItem(propData.item)
                    itemData = itemData[1]
                    if itemData then
                        local iconSp = G_getItemIcon(itemData,iconHeight,nil,nil,nil,nil,nil,nil,nil,nil,iconHeight)
                        iconSp:setAnchorPoint(ccp(0.5,0.5))
                        iconSp:setPosition(bgWidth/2,bgHeight/2+10)
                        backSprie:addChild(iconSp,1)

                        local nameLb = GetTTFLabelWrap(itemData.name,G_getLS(G_t11,16),CCSizeMake(cellWidth-10,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                        nameLb:setAnchorPoint(ccp(0.5,1))
                        nameLb:setPosition(iconSp:getPositionX(), bgHeight-5)
                        backSprie:addChild(nameLb,1)

                        local needSp = CCSprite:createWithSpriteFrameName("bm_need_icon.png")
                        needSp:setAnchorPoint(ccp(1,0.5))
                        needSp:setPosition(bgWidth/2+5,45)
                        backSprie:addChild(needSp)

                        local needNumLb = GetTTFLabelWrap(bestMixerVoApi:getItemNeedNum(propData.key),G_t11,CCSizeMake(cellWidth-10,0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                        needNumLb:setAnchorPoint(ccp(0,0.5))
                        needNumLb:setPosition(needSp:getPositionX()+10, needSp:getPositionY())
                        backSprie:addChild(needNumLb,1)
                        self.needNumLbTb[propData.key] = needNumLb
                        if bestMixerVoApi:getINeedFlag()==propData.key then
                            needNumLb:setColor(G_ColorEquipGreen)
                        end

                        local mixNum = bestMixerCfg.main.mergeRate
                        local hasNum = bestMixerVoApi:getItemPutInNum(propData.key)
                        local percent = (hasNum/mixNum)*100
                        AddProgramTimer(backSprie,ccp(bgWidth/2,18),11,12,hasNum.."/"..mixNum,"bm_bar_bg.png","bm_green_bar.png",13)
                        local timerSp = tolua.cast(backSprie:getChildByTag(11),"CCProgressTimer")
                        if timerSp then
                            timerSp:setPercentage(percent)
                            self.timerSpTb[propData.key] = timerSp
                            local putInNumLb = tolua.cast(timerSp:getChildByTag(12),"CCLabelTTF")
                            if putInNumLb then
                                self.putInNumLbTb[propData.key] = putInNumLb
                            end
                        end
                    end
                end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded" then
    end
end

function bestMixerPutInDialog:refreshContent(itemKey,operate)
    if self and self.bgLayer then
        -- 刷新需求数量
        if (operate==0 or operate==1) and self.needNumLbTb and self.needNumLbTb[itemKey] then
            self.needNumLbTb[itemKey]:setString(bestMixerVoApi:getItemNeedNum(itemKey))
            if bestMixerVoApi:getINeedFlag()==itemKey then
                self.needNumLbTb[itemKey]:setColor(G_ColorEquipGreen)
            end
        end
        -- 刷新进度条
        if (operate==0 or operate==2) and self.timerSpTb and self.timerSpTb[itemKey] then
            local hasNum = bestMixerVoApi:getItemPutInNum(itemKey)
            local mixNum = bestMixerCfg.main.mergeRate
            self.timerSpTb[itemKey]:setPercentage((hasNum/mixNum)*100)
            if self.putInNumLbTb and self.putInNumLbTb[itemKey] then
                self.putInNumLbTb[itemKey]:setString(hasNum.."/"..mixNum)
            end
        end
        if self.myMixCoinLb then
            self.myMixCoinLb:setString(FormatNumber(bestMixerVoApi:getMyMixCoin()))
        end
    end
end

function bestMixerPutInDialog:dispose()
    eventDispatcher:removeEventListener("bestMixer.putIn.refresh",self.refreshListener)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
