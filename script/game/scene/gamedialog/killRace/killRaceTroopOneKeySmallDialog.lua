-- 夺海奇兵 一键兑换确认面板
killRaceTroopOneKeySmallDialog=smallDialog:new()

function killRaceTroopOneKeySmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function killRaceTroopOneKeySmallDialog:init(layerNum,content,oneKeyCallBack)
    self.isTouch=nil
    self.isUseAmi=true
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_small_dialog_bg.png",CCRect(280, 84, 1, 1),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(560,670)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    
    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 22
    end

    local titleLb=GetTTFLabelWrap(getlocal("killRace_troop_one_key_prompt"),fontSize,CCSizeMake(self.bgSize.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-26))
    dialogBg:addChild(titleLb)

    -- 消耗
    local costLb=GetTTFLabelWrap(getlocal("activity_tankjianianhua_Consume"),fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    costLb:setAnchorPoint(ccp(0.5,0.5))
    costLb:setPosition(ccp(190,self.bgSize.height-80))
    costLb:setColor(G_ColorServerLocalBlue)
    dialogBg:addChild(costLb)

    -- 获得
    local receiveLb=GetTTFLabelWrap(getlocal("huode"),fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    receiveLb:setAnchorPoint(ccp(0.5,0.5))
    receiveLb:setPosition(ccp(430,self.bgSize.height-80))
    receiveLb:setColor(G_ColorServerLocalBlue)
    dialogBg:addChild(receiveLb)

    local cellNum = SizeOfTable(content)
    local cellWidth=self.bgSize.width-40
    local cellHeight=120
    local cellSize=CCSizeMake(cellWidth,cellHeight)
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return cellSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            -- 舰队id
            local tankId = content[idx+1]
            tankId = tonumber(RemoveFirstChar(tankId))
            -- 消耗数量
            local costNum = killRaceVoApi:getTroopExchangeCostNum(idx+1)
            -- 此舰队配置
            local tmpTankCfg = tankCfg[tankId]

            -- 兑换第几次
            local indexSp=CCSprite:createWithSpriteFrameName("troops_pos_"..(idx+1)..".png")
            indexSp:setAnchorPoint(ccp(0.5,0.5))
            indexSp:setPosition(ccp(40+indexSp:getContentSize().width/2,cellHeight/2))
            cell:addChild(indexSp)

            -- 中间方向箭头
            local directSp = CCSprite:createWithSpriteFrameName("leftBtnGreen.png")
            directSp:setAnchorPoint(ccp(0.5,0.5))
            directSp:setPosition(ccp(cellWidth/2+30,cellHeight/2))
            directSp:setFlipX(true)
            cell:addChild(directSp)

            local iconWidth = 80
            -- 一行两个
            for k=1,2,1 do
                -- 舰队图标
                local tankIcon = CCSprite:createWithSpriteFrameName(tmpTankCfg.icon)
                tankIcon:setAnchorPoint(ccp(0.5,0.5))
                local iconScale = iconWidth/tankIcon:getContentSize().width
                tankIcon:setPosition(ccp(cellWidth/2+30+math.pow(-1,k)*(iconWidth/2+directSp:getContentSize().width+30),cellHeight/2))
                tankIcon:setScale(iconScale)
                cell:addChild(tankIcon)

                -- 舰队数量
                local tankNum = costNum
                if k==2 then
                    tankNum = killRaceCfg.troopsNum
                end
                -- 舰队数量
                local numLb = GetTTFLabelWrap(tankNum,fontSize,CCSizeMake(iconWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                numLb:setAnchorPoint(ccp(0.5,1))
                numLb:setPosition(ccp(tankIcon:getPositionX(),tankIcon:getPositionY()-iconWidth/2-5))
                cell:addChild(numLb)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,550),nil)
    tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    tableView:setPosition(ccp(20,15))
    self.bgLayer:addChild(tableView)
    tableView:setMaxDisToBottomOrTop(120)

    local requestBtnBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_near_bottom_bg.png",CCRect(53,30,1,1),function()end)
    requestBtnBg:setContentSize(CCSizeMake(217,60))
    requestBtnBg:setAnchorPoint(ccp(0.5,1))
    requestBtnBg:setPosition(ccp(self.bgSize.width/2,7))
    dialogBg:addChild(requestBtnBg)

    --确定
    local function confirmHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if oneKeyCallBack then
            oneKeyCallBack()
        end
        self:close()
    end
    self.sureBtn=GetButtonItem("newUI_near_change_btn.png","newUI_near_change_btn_down.png","newUI_near_change_btn_down.png",confirmHandler,1,getlocal("ok"),25,11)
    local sureMenu=CCMenu:createWithItem(self.sureBtn)
    sureMenu:setPosition(ccp(requestBtnBg:getContentSize().width/2,requestBtnBg:getContentSize().height/2+4))
    sureMenu:setTouchPriority(-(layerNum-1)*20-4)
    requestBtnBg:addChild(sureMenu)
    
    local function touchLuaSpr()
        if isMoved==false then
            if self.bgLayer~=nil then
                PlayEffect(audioCfg.mouseClick)
                self:close()
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function killRaceTroopOneKeySmallDialog:dispose()
end







