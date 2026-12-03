heroMinisterFJDialog = smallDialog:new()
function heroMinisterFJDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 600
    nc.thisH = 500

    return nc
end

function heroMinisterFJDialog:init(layerNum, id, callBack)
    
    self.layerNum = layerNum
    self.callBack=callBack
    self.id=id

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb41"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.thisW - 4,self.thisH-60-100-30))
    contentBg:setPosition(ccp(self.thisW / 2, 130))
    self.bgLayer:addChild(contentBg)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-3)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView(id, callBack)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function heroMinisterFJDialog:initTableView(id, callBack)
    local curNum=heroMinisterVoApi:getBagNum(id)
    local type=string.sub(id, 1,2)
    local expItem={}
    local oneNum=0

    if type=="mf" then
        local cfg=ministerCfg.mFragmentList[id]
        local cfg2=ministerCfg.ministerList[cfg.mid]
        expItem=ministerCfg.mExpProp
        oneNum=cfg.decompose
        iconStr="minister_prop_p1.png"
    else
        local cfg=ministerCfg.sFragmentList[id]
        local cfg2=ministerCfg.buffEffectList[cfg.eid]
        expItem=ministerCfg.sExpProp
        oneNum=cfg.decompose
        iconStr="minister_prop_p2.png"
    end
    self.oneNum=oneNum
    -- icon
    local rd={}
    rd.minister={}
    rd.minister[1]={}
    rd.minister[1][id]=1
    local item1=FormatItem(rd, true, true)[1]
    G_addItem(self.bgLayer, self.layerNum+1, ccp(self.thisW*0.25, self.thisH-120), 100, item1, {anchorCcp=ccp(0.5,0.5), touchNum=5, isHideInfoPanelNum=true})
    
    G_addSp(self.bgLayer, ccp(self.thisW*0.5,self.thisH-120), "minister_arrow3.png", {anchorCcp=ccp(0.5,0.5)})

    local item2=FormatItem(expItem, true, true)[1]
    G_addItem(self.bgLayer, self.layerNum+1, ccp(self.thisW*0.75, self.thisH-120), 100, item2, {anchorCcp=ccp(0.5,0.5), touchNum=5})

    -- slider
    self:initSlider(curNum)

    local function sureFun()
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                
                if self.callBack then
                    self.callBack(self.costNum)
                end
                self:close()
                local tipstr=getlocal("heroMiniSter_lb60", {FormatNumber(self.costNum*oneNum)})
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipstr,28,nil,nil)
            end
        end
        socketHelper:minister_unset(id, self.costNum, getDataback)
    end
    local function fjFun( ... )
        local dhNum=self.costNum
        local getNum=FormatNumber(self.costNum*oneNum)
        local tipstr=getlocal("heroMiniSter_lb59",{dhNum, getNum})
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),tipstr,nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5,10), getlocal("aiTroops_lb41"), "minister_btn1.png", "minister_btn2.png", fjFun, {touchNum=5, anchorCcp=ccp(0.5,0)})

    G_addSp(self.bgLayer, ccp(self.thisW*0.5-25,90), iconStr, {anchorCcp=ccp(1,0.5), scale=0.4})
    self.expLb=G_addLb(self.bgLayer, ccp(self.thisW*0.5-25,90), "x"..FormatNumber(self.costNum*oneNum), 22, {anchorCcp=ccp(0,0.5)})
end

function heroMinisterFJDialog:fjFun()
    local function getDataback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            heroMinisterVoApi:updateData(sData)
            self:updateUI()

            if self.callBack then
                self.callBack()
            end
            self:close()

            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb55"),28,nil,nil)
        end
    end
    local function sureFun( ... )
        socketHelper:minister_unset(self.skillId, nil, getDataback)
    end
end

function heroMinisterFJDialog:initSlider(maxNum)
    local minNum=1
    local function changeLb(value)
        self.costNum=value
        if self.expLb then
            self.expLb:setString("x"..FormatNumber(self.costNum*self.oneNum))
        end
        if self.costLb then
            self.costLb:setString(FormatNumber(value).."/"..FormatNumber(maxNum))
        end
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
    slider:setPosition(self.thisW*0.5,180)
    self.bgLayer:addChild(slider,2)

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
    self.bgLayer:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+20,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local bgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_Bg.png");
    bgSp:setAnchorPoint(ccp(0,0));
    bgSp:setPosition(dx-60,dy+30);
    self.bgLayer:addChild(bgSp);

    local costLb = GetTTFLabel(FormatNumber(minNum).."/"..FormatNumber(maxNum), 25)
    costLb:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:addChild(costLb)
    costLb:setPosition(60, bgSp:getContentSize().height*0.5)
    self.costLb=costLb
end

function heroMinisterFJDialog:dispose()

    self.thisW = nil
    self.thisH = nil
    
end
