warAirShipFJPanel = smallDialog:new()
function warAirShipFJPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 440

    G_ap("public/warAirShip/warAirShip_streng", 1, true)
    G_ap("boatImage/newUI2/newUI_tankFactory")
    return nc
end

function warAirShipFJPanel:init(layerNum, item, cfg, callBack)
    
    self.layerNum = layerNum
    self.callBack=callBack

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb41"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView(item, cfg, callBack)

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
function warAirShipFJPanel:initTableView(item, cfg, callBack)
    local bkgSp=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-50), "warAirShip_sd_bkg2.png", {anchorCcp=ccp(0.5,1)})
    G_addItem(bkgSp, self.layerNum, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+15), 100, item, {anchorCcp=ccp(0.5,0.5), touchNum=5})
    local nameLb=G_addLb(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5-42), getlocal(item.name), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})

    -- slider
    self:initSlider(item.num, 1)

    local function sureFun()
        local function initDataFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                warAirShipVoApi:initData(sData.data.userairship)
                if self.callBack then
                    self.callBack()
                end

                if sData and sData.data and sData.data.reward then
                    FormatItem2(sData.data.reward, nil, true)
                end

                self:close()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_store_fj_success"),30)
            end
        end
        
        if item and item.eType and item.eType=="sf" then
            -- 飞艇碎片分解
            socketHelper:airship_decwf(item.key, self.costNum, initDataFun)
        else
            -- 武器碎片分解
            socketHelper:airship_decaf(item.key, self.costNum, initDataFun)
        end
    end
    local function fjFun()
        local rewardTb = warAirShipVoApi:getSaleReward(item, self.costNum)
        G_showBulkSaleReward(self.layerNum+2,rewardTb,sureFun,self.costNum)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5,25), getlocal("aiTroops_lb41"), "newUI_btn1.png", "newUI_btn1.png", fjFun, {touchNum=5, anchorCcp=ccp(0.5,0)})

    -- G_addSp(self.bgLayer, ccp(self.thisW*0.5-25,90), item.pic, {anchorCcp=ccp(1,0.5), scale=0.4})
    -- self.expLb=G_addLb(self.bgLayer, ccp(self.thisW*0.5-25,90), "x"..cfg.needNums, 22, {anchorCcp=ccp(0,0.5)})
end

function warAirShipFJPanel:initSlider(maxNum, oneNum)
    local minNum=1
    local function changeLb(value)
        self.costNum=value
        -- if self.expLb then
        --     self.expLb:setString("x"..FormatNumber(self.costNum*oneNum))
        -- end
        if self.costLb then
            self.costLb:setString(FormatNumber(value).."/"..FormatNumber(maxNum))
        end
    end
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        changeLb(count)
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum);
    slider:setMaximumValue( maxNum );
    slider:setValue(minNum);
    slider:setPosition(self.thisW*0.5,160)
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
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-30,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(minusSp,10)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+20,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(addSp,10)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local bgSp = CCSprite:createWithSpriteFrameName("newUI_lbBkg.png");
    bgSp:setAnchorPoint(ccp(0.5,0));
    bgSp:setPosition(self.thisW*0.5,dy-66);
    self.bgLayer:addChild(bgSp,10);

    local costLb = GetTTFLabel(FormatNumber(minNum).."/"..FormatNumber(maxNum), 20)
    costLb:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:addChild(costLb)
    costLb:setPosition(G_getW(bgSp)*0.5, G_getH(bgSp)*0.5)
    self.costLb=costLb
end

function warAirShipFJPanel:dispose()
    G_rp("public/warAirShip/warAirShip_streng", 1)
    G_rp("boatImage/newUI2/newUI_tankFactory")
    self.thisW = nil
    self.thisH = nil
    
end
