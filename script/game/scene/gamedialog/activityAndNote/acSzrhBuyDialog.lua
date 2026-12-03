acSzrhBuyDialog = smallDialog:new()

function acSzrhBuyDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    G_ap("boatImage/newUI2/newUI_tankFactory")
    return nc
end

function acSzrhBuyDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    local bgWidth = 540
    local bgHeight = 500
    self.dialogWidth = bgWidth

    local vo = acSzrhVoApi:getAcVo()
    local cfg = acSzrhVoApi:getCfg()

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_szrh_buyItem"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    G_addSp(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),noTouch=true})

    local itemIconSp,itemIconScale = G_addItem(self.bgLayer, self.layerNum, ccp(bgWidth/2,bgHeight-80), 100, FormatItem({szrh={p1=1,index=1}})[1], {anchorCcp=ccp(0.5,1),touchNum=6, isShowNum=true})
    local itemNameLb = G_addLb(self.bgLayer, ccp(itemIconSp:getPositionX(),itemIconSp:getPositionY()-itemIconSp:getContentSize().height*itemIconScale-10), FormatItem({szrh={p1=1,index=1}})[1].name, G_getLS(20,16), {anchorCcp=ccp(0.5,1),fColor=G_ColorYellowPro})

    local costItemLb = nil -- 消耗道具的数量
    local costItemLb1 = nil
    local getItemLbTb = {}
    local selectNum = 0
    local deductNumLb = nil -- 抵扣道具的数量
    local sliderPosY = itemNameLb:getPositionY()-itemNameLb:getContentSize().height-10

    G_addScale9Sp(self.bgLayer,ccp(self.bgSize.width/2,sliderPosY-70),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(self.bgSize.width-10,80),{anchorCcp=ccp(0.5,0.5),childNum=2})

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if costItemLb then
                costItemLb:setString(FormatNumber(math.floor(self.slider:getValue())*cfg.price))
                costItemLb1:setString(FormatNumber(self:calculate()))
            end
            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..100)
            end
            if getItemLbTb then
                for k, v in pairs(getItemLbTb) do
                    v:setString(selectNum*v.num)
                end
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum+1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(1)
    self.slider=slider

    slider:setMaximumValue(100)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(bgWidth/2+50, sliderPosY-70)
    slider:setTag(99)
    slider:setScaleX(0.8)
    self.bgLayer:addChild(slider,3)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= 100 then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= 1 then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(1,0.5))
    addSp:setPosition(bgWidth-35,slider:getPositionY())
    self.bgLayer:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0,0.5))
    minusSp:setPosition(135,addSp:getPositionY())
    self.bgLayer:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)

    slider:setValue(1)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= 1 and valueNum <= 100 then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        local numLen = string.len(100)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_lbBkg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(60,sliderPosY-70)
    self.bgLayer:addChild(numBg,3)

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..100,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    -- 底下的描述文本
    local botBtnY = 25
    local botDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 130), getlocal("ac_szrh_buyDesc"), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0), childNum=1, lbType="center"})

    local btnItem
    local function confirm()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if selectNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.szrh then
                -- print("购买融合卡"..selectNum.."个")
                playerVoApi:setGems(playerVoApi:getGems()-self:calculate())
                acSzrhVoApi:updata(sData.data.szrh)
                local vo = acSzrhVoApi:getAcVo()
                if sData.data.szrh.reward then
                    FormatItem2(sData.data.szrh.reward,true,true)
                end
                self.acDialog.item1Lb:setString(""..vo.p1)
                self.acDialog.item1 = vo.p1
                self.acDialog:updateBtn()
                self:close()
                G_rp("boatImage/newUI2/newUI_tankFactory")
            end
        end
        socketHelper:szrh_buy(selectNum,cb)
    end
    btnItem = GetButtonItem6("newUI_btn5.png",confirm,getlocal("buy"),G_getLS(20,16))
    btnItem:setAnchorPoint(ccp(0.5,0))
    btnItem:setPosition(bgWidth/2,botBtnY)
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu)

    local costItem
    costItem = G_addSp(self.bgLayer, ccp(btnItem:getPositionX()-50,btnItem:getPositionY()+btnItem:getContentSize().height+20), "IconGold.png", {anchorCcp=ccp(1,0.5),noTouch=true})
    costItemLb = G_addLb(self.bgLayer, ccp(costItem:getPositionX(),costItem:getPositionY()), FormatNumber(cfg.price), 20, {anchorCcp=ccp(0,0.5)})

    G_addSp(self.bgLayer,ccp(costItem:getPositionX(),costItem:getPositionY()),"redline.jpg",{anchorCcp=ccp(0,0.5),scaleX=10,noTouch=true})

    local costItem1 = G_addSp(self.bgLayer, ccp(btnItem:getPositionX()+30,btnItem:getPositionY()+btnItem:getContentSize().height+20), "IconGold.png", {anchorCcp=ccp(1,0.5),noTouch=true})
    costItemLb1 = G_addLb(self.bgLayer, ccp(costItem1:getPositionX(),costItem1:getPositionY()), FormatNumber(self:calculate()), 20, {anchorCcp=ccp(0,0.5)})

    costItemLb:setString(FormatNumber(cfg.price))
    costItemLb1:setString(FormatNumber(self:calculate()))

    return self.dialogLayer
end

function acSzrhBuyDialog:calculate()
    local vo = acSzrhVoApi:getAcVo()
    local cfg = acSzrhVoApi:getCfg()
    
    local buyNum = math.floor(self.slider:getValue())
    local buyed = vo.buyTimes
    if buyed >= cfg.discountTimes then
        return buyNum * cfg.price
    else
        local disTime = cfg.discountTimes - vo.buyTimes
        if disTime >= buyNum then
            return buyNum * cfg.discountPrice
        else
            return disTime * cfg.discountPrice + (buyNum - disTime) * cfg.price
        end
    end
end