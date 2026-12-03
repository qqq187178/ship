--异星武器碎片分解小面板
alienWeaponFragmentDecomposeDialog=smallDialog:new()

function alienWeaponFragmentDecomposeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=400
    self.dialogWidth=550
    self.parent=nil
    self.fragmentID = nil
    self.slider = nil
    self.productNumLbTb = nil
    return nc
end

function alienWeaponFragmentDecomposeDialog:init(fragmentID,layerNum,parent)
    self.fragmentID = fragmentID
	self.layerNum=layerNum
    self.parent=parent

	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,1,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    
    local products=alienWeaponVoApi:getDeComposeProducts(fragmentID)

    self.dialogHeight=400 + math.ceil(SizeOfTable(products)/2) * 100

    local size=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(size)
    self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);

    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width-12,size.height-closeBtnItem:getContentSize().height-10))
	dialogBg:addChild(self.closeBtn)
    
    local titleStr=getlocal("alienWeapon_deCompose")
    local titleLb=GetTTFLabel(titleStr,22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-10))
    dialogBg:addChild(titleLb)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    

    local sp1=G_addScale9Sp(dialogBg, ccp(10, 100), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-20, self.dialogHeight-160), {anchorCcp=ccp(0,0), childNum=1} )
    local sp2=G_addSp(sp1, ccp(G_getW(sp1)*0.5,G_getH(sp1)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), getlocal("accessory_sell_desc"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    self.productNumLbTb = {}
    for k,v in pairs(products) do
        local mIcon=G_getItemIcon(v,100,true,layerNum+1)
        mIcon:setAnchorPoint(ccp(0.5,0))
        mIcon:setPosition(G_getW(sp1)*0.5, G_getH(sp1)-160)
        mIcon:setIsSallow(false)
        mIcon:setTouchPriority(-(layerNum-1)*20-3)
        sp1:addChild(mIcon)

        local numLb=GetTTFLabel("x"..FormatNumber(v.num),20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(G_getW(mIcon)-3, 3)
        mIcon:addChild(numLb)

        self.productNumLbTb[v.key] = {numLb,v}
    end

    local function onClickCancel()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local cancelItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onClickCancel,2,getlocal("cancel"),22)
    local cancelBtn=CCMenu:createWithItem(cancelItem);
    cancelBtn:setPosition(ccp(size.width-120,60))
    cancelBtn:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(cancelBtn)

    local function onClickSell()
        PlayEffect(audioCfg.mouseClick)
        self:deCompose()
    end
    self.confirmItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onClickSell,2,getlocal("confirm"),22)
    local confirmBtn=CCMenu:createWithItem(self.confirmItem);
    confirmBtn:setPosition(ccp(120,60))
    confirmBtn:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(confirmBtn)


    --玩家自行设定分解个数 start
    local sliderY = 155
    local fragmentNum=alienWeaponVoApi:getWeaponFragmentNumById(fragmentID)
    if fragmentNum < 1 then
        fragmentNum = 1
    end

    local bgSp = CCSprite:createWithSpriteFrameName("newUI_numBkg.png")
    bgSp:setAnchorPoint(ccp(0,0.5))
    bgSp:setPosition(13,sliderY)
    dialogBg:addChild(bgSp,5)

    local m_numLb=GetTTFLabel(" ",22)
    m_numLb:setPosition(G_getC(bgSp))
    bgSp:addChild(m_numLb,6)

    local function sliderTouch(handler,object)
        if newGuidMgr:isNewGuiding() == true then
            do
                return
            end
        end

        local count = math.floor(object:getValue())
        m_numLb:setString(count)
        local products = alienWeaponVoApi:getDeComposeProducts(self.fragmentID,count)
        for k,v in pairs(products) do
            if self.productNumLbTb[v.key] then
                self.productNumLbTb[v.key][1]:setString("x"..FormatNumber(v.num))
                self.productNumLbTb[v.key][2].num = v.num
            end
        end
    end

    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    self.slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    self.slider:setTouchPriority(-(self.layerNum-1)*20-2)
    self.slider:setIsSallow(true)
    
    self.slider:setMinimumValue(1)
    
    self.slider:setMaximumValue(fragmentNum)
    
    self.slider:setValue(fragmentNum)
    self.slider:setPosition(ccp(320,sliderY))
    dialogBg:addChild(self.slider,6)
    m_numLb:setString(math.floor(self.slider:getValue()))
    
    
    local function touchAdd()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self.slider:setValue(self.slider:getValue()+1)
        local products = alienWeaponVoApi:getDeComposeProducts(self.fragmentID,self.slider:getValue())
        for k,v in pairs(products) do
            if self.productNumLbTb[v.key] then
                self.productNumLbTb[v.key][1]:setString("x"..FormatNumber(v.num))
                self.productNumLbTb[v.key][2].num = v.num
            end
        end
    end
    
    local function touchMinus()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        if self.slider:getValue()>1 then
            self.slider:setValue(self.slider:getValue()-1)
            local products = alienWeaponVoApi:getDeComposeProducts(self.fragmentID,self.slider:getValue())
            for k,v in pairs(products) do
                if self.productNumLbTb[v.key] then
                    self.productNumLbTb[v.key][1]:setString("x"..FormatNumber(v.num))
                    self.productNumLbTb[v.key][2].num = v.num
                end
            end
        end
    end
    
    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(500,sliderY))
    dialogBg:addChild(addSp,6)
    addSp:setTouchPriority(-(self.layerNum-1)*20-3)
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(ccp(150,sliderY))
    dialogBg:addChild(minusSp,6)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-3)
    --玩家自行设定分解个数 end
        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function alienWeaponFragmentDecomposeDialog:deCompose()
    self.confirmItem:setEnabled(false)
    local function afterDeCompose()
        if(self.parent~=nil and self.parent.refresh)then
            self.parent:refresh()
        end
        self:close()
    end
    alienWeaponVoApi:fragmentDeCompose(self.fragmentID,math.floor(self.slider:getValue()),afterDeCompose)
end

function alienWeaponFragmentDecomposeDialog:dispose()
    self.dialogHeight=nil
    self.dialogWidth=nil
    self.parent=nil
    self.fragmentID = nil
    self.slider = nil
    self.productNumLbTb = nil
end