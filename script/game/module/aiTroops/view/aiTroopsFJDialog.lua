aiTroopsFJDialog = smallDialog:new()
function aiTroopsFJDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = G_SW - 40
    nc.thisH = 430
    nc.costNum=0

    return nc
end

function aiTroopsFJDialog:init(layerNum, callBack, item)
    
    self.layerNum = layerNum+1
    self.callBack=callBack
    self.item=item

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb41"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if self.callBack then
            self.callBack()
        end
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)


    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function aiTroopsFJDialog:initTableView()
    self.tvW=self.thisW
    self.tvH=self.thisH-30
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end

function aiTroopsFJDialog:tvHandler(cell,idx,cellH)
    local sy=self.tvH-30
    G_addItem(cell, self.layerNum, ccp(20, sy), 100, self.item, {anchorCcp=ccp(0,1), touchNum=5})
    local hasNum=aiTroopsVoApi:getAiNum(self.item.key)
    G_addLb(cell, ccp(20, sy-120), getlocal("aiTroops_lb27",{hasNum}), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    G_addLb(cell, ccp(135, sy-20), self.item.name, G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    G_addWrapLb(cell, ccp(135, sy-60), getlocal(self.item.desc), G_getLS(20,16), 400, {anchorCcp=ccp(0,0.5), fColor=G_ColorGreen})

    self.getLb=G_addLb(self.bgLayer, ccp(self.tvW*0.5, 65), getlocal("aiTroops_lb44",{0}), G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
    self:initSlider(cell, hasNum)

    local function fjHandler( ... )
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)

                local oneNum=aiTroopsCfg.fragment[self.item.key].decompose
                local r=aiTroopsCfg.decomposeProp[1].r
                FormatItem2(r, nil, true, self.costNum*oneNum)
                if self.callBack then
                    self.callBack()
                end
                self:close()
            end
        end
        
        local function sureFun()
            socketHelper:aitroop_decpro(self.item.key, self.costNum, realSwitchSubTab)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("aiTroops_lb72", {self.costNum, self.item.name}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    local wishBtn=G_addBtn(cell, self.layerNum, ccp(self.tvW*0.5,10), getlocal("aiTroops_lb41"), "ac_common_btn7.png", "ac_common_btn8.png", fjHandler, {touchNum=5, anchorCcp=ccp(0.5,0)})

    -- local vo=AITroopsFleetVoApi:getAiTroopsVo()
    -- G_addLb(self.bgLayer, ccp(self.tvW*0.5, 10), getlocal("aiTroops_lb55",{FormatNumber(vo.exp)}), G_getLS(20,18), {anchorCcp=ccp(0.5,0)})
end

function aiTroopsFJDialog:initSlider(cell,maxNum)
    local minNum=1
    local oneNum=aiTroopsCfg.fragment[self.item.key].decompose
    local function changeLb(value)
        self.costNum=value
        if self.costLb then
            self.costLb:setString(value)
        end
        local showNum=value*oneNum
        self.getLb:setString(getlocal("aiTroops_lb44",{FormatNumber(showNum)}))
    end
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        changeLb(count)
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum);
    slider:setMaximumValue( maxNum );
    slider:setValue(minNum);
    slider:setPosition(self.tvW*0.5,130)
    cell:addChild(slider,2)

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-30,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    cell:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+10,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    cell:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    -- local goldIcon = CCSprite:createWithSpriteFrameName("blueBg.png")
    -- goldIcon:setAnchorPoint(ccp(0,0.5))
    -- goldIcon:setScale(0.5)
    -- goldIcon:setPosition(5,dy)
    -- cell:addChild(goldIcon)

    local bgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_Bg.png");
    bgSp:setAnchorPoint(ccp(0,0));
    bgSp:setPosition(dx-60,dy+30);
    cell:addChild(bgSp);

    local costLb = GetTTFLabel(minNum, 25)
    costLb:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:addChild(costLb)
    costLb:setPosition(60, bgSp:getContentSize().height*0.5)
    self.costLb=costLb
end

function aiTroopsFJDialog:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function aiTroopsFJDialog:dispose()
    self.thisW = nil
    self.thisH = nil
    self.costNum=0
end
