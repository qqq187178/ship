-- 武器研发中心 贸易护航队列+刺激探宝队列展示面板
alienWeaponTradeQueueSmallDialog=smallDialog:new()
function alienWeaponTradeQueueSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 560
    nc.dialogHeight = 520

    return nc
end

function alienWeaponTradeQueueSmallDialog:init(layerNum)

    self.layerNum=layerNum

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
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-8,self.dialogHeight-closeBtnItem:getContentSize().height-8))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 24,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("alienWeapon_fightingList"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local bgHeight = self.dialogHeight-85-50
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-20,bgHeight))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-55))
    dialogBg:addChild(blackBg)
    
    local cellWidth,cellHeight = blackBg:getContentSize().width-10,124
    self.tradeList = self:getTradeList()
    self.tacLotteryInfo = tacticalVoApi:getLotteryInfo()
    local cellNum = SizeOfTable(self.tradeList)
    local listTv
    self.needTickTb = {}
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if self.tacLotteryInfo then
                return cellNum + 1
            end
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local bgSp = CCSprite:createWithSpriteFrameName("newUI_task_item_bg.png")
            bgSp:setScaleX(cellWidth/bgSp:getContentSize().width)
            bgSp:setAnchorPoint(ccp(0,0))
            bgSp:setPosition(0,3)
            cell:addChild(bgSp)
            if self.tacLotteryInfo and idx == 0 then--刺激探宝
                self.tacTickTb = {}
                local iconSp = CCSprite:createWithSpriteFrameName("tacLottery_icon.png")
                iconSp:setAnchorPoint(ccp(0,0.5))
                iconSp:setPosition(25,cellHeight/2)
                cell:addChild(iconSp,2)

                local iconBgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
                iconBgSp:setAnchorPoint(ccp(0.5,0.5))
                iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,cellHeight/2)
                cell:addChild(iconBgSp,1)

                local taskQuality = self.tacLotteryInfo:getTaskQuality()
                local nameLb=GetTTFLabel(getlocal("tacLottery_withColor",{getlocal("tacLottery_quality"..taskQuality)}),G_t5)
                nameLb:setAnchorPoint(ccp(0,1))
                nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+5,iconSp:getPositionY()+iconSp:getContentSize().height/2+3)
                nameLb:setColor(tacticalVoApi:getTaskQualityColor(taskQuality))
                cell:addChild(nameLb)

                local leftTime = self.tacLotteryInfo.et-base.serverTime
                local oldTime = base.serverTime-self.tacLotteryInfo.st
                local totalTime = self.tacLotteryInfo.et-self.tacLotteryInfo.st
                local leftTimeStr = getlocal("taskCompleted")
                if leftTime>0 then
                    leftTimeStr = GetTimeStrForFleetSlot(leftTime)
                end

                local leftLb=GetTTFLabel(getlocal("costTime1",{leftTimeStr}),G_t5)
                leftLb:setAnchorPoint(ccp(0,0.5))
                leftLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+5,iconSp:getPositionY())
                cell:addChild(leftLb)
                self.tacTickTb.leftLb = leftLb

                AddProgramTimer(cell,ccp(cellWidth/2+13,30),110,111,nil,"newUI_task_time_bg.png","newUI_task_time_bar.png",112,0.75,0.8,nil,nil,nil,true)
                local timerSpriteLv = cell:getChildByTag(110)
                timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
                local percent = oldTime/totalTime
                if percent>1 then
                    percent = 1
                end
                timerSpriteLv:setPercentage(percent*100)
                self.tacTickTb.timer = timerSpriteLv

                local function showSDialog()
                    self.lotterySDialog = tacticalVoApi:showLotterySDialog(self.layerNum+1,self,self.tacLotteryInfo)
                end
                local function showInfo()
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    tacticalVoApi:getLotteryData(showSDialog)
                end
                local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,114,nil,nil)
                local infoBtn = CCMenu:createWithItem(infoItem)
                infoBtn:setPosition(cellWidth-55,cellHeight/2)
                infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
                cell:addChild(infoBtn)
            else
                local index
                if self.tacLotteryInfo then
                    index = idx
                else
                    index = idx+1
                end
                local cellData = self.tradeList[index]
                self.needTickTb[index] = {}

                local iconSp = CCSprite:createWithSpriteFrameName("alienWeaponTrade_ship.png")
                iconSp:setAnchorPoint(ccp(0,0.5))
                iconSp:setPosition(25,cellHeight/2)
                cell:addChild(iconSp,2)

                local bgPicTb = {"greenBg.png","blueBg.png","purpleBg.png"}
                local iconBgSp = CCSprite:createWithSpriteFrameName(bgPicTb[cellData.color])
                iconBgSp:setAnchorPoint(ccp(0.5,0.5))
                iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,cellHeight/2)
                cell:addChild(iconBgSp,1)

                local nameLb=GetTTFLabel(getlocal("alienWeapon_trade_task_name_"..cellData.color),G_t5)
                nameLb:setAnchorPoint(ccp(0,1))
                nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+5,iconSp:getPositionY()+iconSp:getContentSize().height/2+3)
                nameLb:setColor(G_AccessoryColorTb[cellData.color])
                cell:addChild(nameLb)

                local leftTime = cellData.et-base.serverTime
                local oldTime = base.serverTime-cellData.st
                local totalTime = cellData.et-cellData.st
                local leftTimeStr = getlocal("taskCompleted")
                if leftTime>0 then
                    leftTimeStr = GetTimeStrForFleetSlot(leftTime)
                end

                local leftLb=GetTTFLabel(getlocal("costTime1",{leftTimeStr}),G_t5)
                leftLb:setAnchorPoint(ccp(0,0.5))
                leftLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+5,iconSp:getPositionY())
                cell:addChild(leftLb)
                self.needTickTb[index].leftLb = leftLb

                AddProgramTimer(cell,ccp(cellWidth/2+13,30),110+index,111+index,nil,"newUI_task_time_bg.png","newUI_task_time_bar.png",112+index,0.75,0.8,nil,nil,nil,true)
                local timerSpriteLv = cell:getChildByTag(110+index)
                timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
                local percent = oldTime/totalTime
                if percent>1 then
                    percent = 1
                end
                timerSpriteLv:setPercentage(percent*100)
                self.needTickTb[index].timer = timerSpriteLv

                local function showInfo()
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    alienWeaponTradeVoApi:showSetTroopDialog(cellData.id,self.layerNum+1,true)
                end
                local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,114,nil,nil)
                local infoBtn = CCMenu:createWithItem(infoItem)
                infoBtn:setPosition(cellWidth-55,cellHeight/2)
                infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
                cell:addChild(infoBtn)                
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(blackBg:getContentSize().width-10,blackBg:getContentSize().height-10),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(5,5)
    listTv:setMaxDisToBottomOrTop(80)
    blackBg:addChild(listTv)

    local function btnHandler()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        G_goToDialog("trade",self.layerNum,false)
    end
    local btnItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",btnHandler,nil,getlocal("alienWeapon_gotoTrade"),G_getLS(20,16))
    -- btnItem:setScale(0.7)
    local btnMenu=CCMenu:createWithItem(btnItem)
    btnMenu:setTouchPriority(-(layerNum-1)*20-5)
    btnMenu:setPosition(ccp(160,50))
    dialogBg:addChild(btnMenu,1)

    local function lotteryHandler()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        tacticalVoApi:showLotteryDialog(layerNum+1)
    end
    local lotteryItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",lotteryHandler,nil,getlocal("alienWeapon_gotoTacLottery"),G_getLS(20,16))
    lotteryItem:setAnchorPoint(ccp(0.5,0.5))
    -- lotteryItem:setScale(0.7)
    local lotteryMenu=CCMenu:createWithItem(lotteryItem)
    lotteryMenu:setTouchPriority(-(layerNum-1)*20-5)
    lotteryMenu:setPosition(ccp(self.dialogWidth-160,50))
    dialogBg:addChild(lotteryMenu,1)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    base:addNeedRefresh(self)
end

function alienWeaponTradeQueueSmallDialog:tick()
    if self.needTickTb then
        for k,v in pairs(self.needTickTb) do
            local cellData = self.tradeList[k]
            if cellData then
                local leftTime = cellData.et-base.serverTime
                local oldTime = base.serverTime-cellData.st
                local totalTime = cellData.et-cellData.st
                local leftTimeStr = getlocal("taskCompleted")
                if leftTime>0 then
                    leftTimeStr = GetTimeStrForFleetSlot(leftTime)
                end
                -- 任务时间
                if v.leftLb then
                    v.leftLb:setString(getlocal("costTime1",{leftTimeStr}))
                end
                -- 进度条
                if v.timer then
                    local percent = oldTime/totalTime
                    if percent>1 then
                        percent = 1
                    end
                    v.timer:setPercentage(percent*100)
                end
            end
        end
    end
    if self.tacTickTb then
        if self.tacLotteryInfo then
            local leftTime = self.tacLotteryInfo.et-base.serverTime
            local oldTime = base.serverTime-self.tacLotteryInfo.st
            local totalTime = self.tacLotteryInfo.et-self.tacLotteryInfo.st
            local leftTimeStr = getlocal("taskCompleted")
            if leftTime>0 then
                leftTimeStr = GetTimeStrForFleetSlot(leftTime)
            end
            -- 任务时间
            if self.tacTickTb.leftLb then
                self.tacTickTb.leftLb:setString(getlocal("costTime1",{leftTimeStr}))
            end
            -- 进度条
            if self.tacTickTb.timer then
                local percent = oldTime/totalTime
                if percent>1 then
                    percent = 1
                end
                self.tacTickTb.timer:setPercentage(percent*100)
            end
        end
    end
end

function alienWeaponTradeQueueSmallDialog:getTradeList()
    local list = {}
    local queue = alienWeaponTradeVoApi:getTradeQueue()
    if queue then
        for k,v in pairs(queue) do
            if v.et and v.st then
                table.insert(list,v)
            end
        end
    end
    return list
end

function alienWeaponTradeQueueSmallDialog:removeLotterySDialog()
    self.lotterySDialog = nil
end

function alienWeaponTradeQueueSmallDialog:dispose()
    base:removeFromNeedRefresh(self)
    self.dialogWidth = nil
    self.dialogHeight = nil
    self.tradeList = nil
    self.tacLotteryInfo = nil
    self.needTickTb = nil
    self.tacTickTb = nil
    self.lotterySDialog = nil
    self = nil
end




