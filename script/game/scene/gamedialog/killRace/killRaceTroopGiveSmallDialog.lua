-- 夺海奇兵 赠送部队小面板
killRaceTroopGiveSmallDialog=smallDialog:new()

function killRaceTroopGiveSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
    self.__index=self

	return nc
end

function killRaceTroopGiveSmallDialog:init(layerNum,content)
	self.isTouch=nil
    self.isUseAmi=true
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_small_dialog_bg.png",CCRect(280, 84, 1, 1),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(560,630)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    
    local titleLb=GetTTFLabelWrap(getlocal("killRace_troop_day_give"),25,CCSizeMake(self.bgSize.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-26))
    dialogBg:addChild(titleLb)
    
    local cellWidth=490
    local cellHeight=120
    local isMoved=false
   
    local cellFontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        cellFontSize = 22
    end
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(content)
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            -- 舰队id
            local tankId = content[idx+1][1]
            -- 舰队数量
            local tankNum = content[idx+1][2]
            tankId = tonumber(RemoveFirstChar(tankId))
            -- 此舰队配置
            local tmpTankCfg = tankCfg[tankId]
            local iconScale = 1
            -- 舰队图标
            local tankIcon = CCSprite:createWithSpriteFrameName(tmpTankCfg.icon)
            tankIcon:setAnchorPoint(ccp(0,0.5))
            tankIcon:setPosition(ccp(25,cellHeight/2))
            iconScale = 80/tankIcon:getContentSize().width
            tankIcon:setScale(iconScale)
            cell:addChild(tankIcon)

            -- 舰队名称
            local nameLb = GetTTFLabelWrap(getlocal(tmpTankCfg.name),cellFontSize,CCSizeMake(cellWidth-105-20-105,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0.5,0.5))
            nameLb:setPosition(ccp(cellWidth/2,tankIcon:getPositionY()))
            cell:addChild(nameLb)

            -- 舰队数量
            local numLb = GetTTFLabelWrap("x"..tankNum,cellFontSize,CCSizeMake(80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            numLb:setAnchorPoint(ccp(0.5,0.5))
            numLb:setPosition(ccp(cellWidth-65,nameLb:getPositionY()))
            cell:addChild(numLb)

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
    
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,560),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    self.tv:setPosition(ccp(60/2,15))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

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
        self:close()
        eventDispatcher:dispatchEvent("guid.killRace.start")
    end
    local sureItem=GetButtonItem("newUI_near_change_btn.png","newUI_near_change_btn_down.png","newUI_near_change_btn_down.png",confirmHandler,1,getlocal("ok"),25,11)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(requestBtnBg:getContentSize().width/2,requestBtnBg:getContentSize().height/2+4))
    sureMenu:setTouchPriority(-(layerNum-1)*20-3)
    requestBtnBg:addChild(sureMenu)
    
    local function touchLuaSpr()
        -- if self.isTouch==true and isMoved==false then
        --     if self.bgLayer~=nil then
        --         PlayEffect(audioCfg.mouseClick)
        --         self:close()
        --     end
        -- end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(220)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function killRaceTroopGiveSmallDialog:dispose()
end







