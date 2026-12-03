-- 夺海奇兵 报名成功小面板
killRaceSignSuccessSmallDialog=smallDialog:new()

function killRaceSignSuccessSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
    self.__index=self

	return nc
end

function killRaceSignSuccessSmallDialog:init(layerNum,callBackHandler)
	self.isTouch=nil
    self.isUseAmi=true
    local size = CCSizeMake(550,670)
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),function()end)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    
    local titleLb=GetTTFLabelWrap(getlocal("serverwarteam_signup_success"),G_t9,CCSizeMake(size.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-50))
    dialogBg:addChild(titleLb)
    
    local cellWidth=510
    local cellHeight=0
    local isMoved=false
    local cellFontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        cellFontSize = 22
    end
    local content = {"",getlocal("killRace_sign_prompt_1"),"",getlocal("killRace_sign_prompt_2"),""}
    local function getCellHeight()
        local labelHeight = 0
        for k,v in pairs(content) do
            -- 舰队名称
            local nameLb = GetTTFLabelWrap(v,G_t5,CCSizeMake(cellWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            -- 坐标下移
            labelHeight = labelHeight + nameLb:getContentSize().height + 15
        end
        return labelHeight
    end
    cellHeight = getCellHeight()

    -- 背景
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
    tvBg:setContentSize(CCSize(cellWidth,450))
    tvBg:setAnchorPoint(ccp(0,0))
    tvBg:setPosition(ccp(20,115))
    dialogBg:addChild(tvBg)
    -- 二级标题背景
    local subTitleBg = CCSprite:createWithSpriteFrameName("killRace_header_bg.png")
    subTitleBg:setAnchorPoint(ccp(0.5,1))
    subTitleBg:setPosition(ccp(tvBg:getContentSize().width/2,tvBg:getContentSize().height))
    tvBg:addChild(subTitleBg)
    -- 二级标题
    local subTitleLb = GetTTFLabelWrap(getlocal("killRace_sign_success"),G_t11,CCSizeMake(subTitleBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    subTitleLb:setAnchorPoint(ccp(0.5,0.5))
    subTitleLb:setPosition(ccp(subTitleBg:getContentSize().width/2,subTitleBg:getContentSize().height/2))
    subTitleBg:addChild(subTitleLb)

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth-10,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            -- y坐标起始
            local labelPosY = cellHeight
            for k,v in pairs(content) do
                -- 文字
                local nameLb = GetTTFLabelWrap(v,cellFontSize,CCSizeMake(cellWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5,1))
                nameLb:setPosition(ccp(cellWidth/2,labelPosY))
                nameLb:setColor(G_ColorServerLocalBlue)
                cell:addChild(nameLb) 
                -- 坐标下移
                labelPosY = labelPosY - nameLb:getContentSize().height - 15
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
    
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,385),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    self.tv:setPosition(ccp(20,120))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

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
        if callBackHandler then
            callBackHandler()
        end
    end
    self.sureBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",confirmHandler,1,getlocal("ok"),G_t8,11)
    local sureMenu=CCMenu:createWithItem(self.sureBtn)
    sureMenu:setPosition(ccp(size.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(sureMenu)
    
    local function touchLuaSpr()
        if self.isTouch==true and isMoved==false then
            if self.bgLayer~=nil then
                PlayEffect(audioCfg.mouseClick)
                self:close()
                if callBackHandler then
                    callBackHandler()
                end
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(220)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function killRaceSignSuccessSmallDialog:dispose()
end







