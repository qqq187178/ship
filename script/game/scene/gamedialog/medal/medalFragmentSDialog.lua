--指挥官勋章碎片 合成/分解 界面
medalFragmentSDialog=smallDialog:new()

function medalFragmentSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end
--fragmentId 勋章碎片ID
function medalFragmentSDialog:init(fragmentId,layerNum)
    local fragmentVo = medalVoApi:getMedalFragmentVoById(fragmentId)
    if fragmentVo == nil then
        do return end
    end
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=550,635
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()


    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local titleLb=GetTTFLabelWrap(medalVoApi:getMedalFragmentName(fragmentId),G_t2,CCSizeMake(bgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(bgWidth/2,bgHeight-23)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local upBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
    upBg:setAnchorPoint(ccp(0.5,0))
    upBg:setContentSize(CCSizeMake(bgWidth-4,bgHeight/2 - 50))
    upBg:setPosition(ccp(bgWidth/2,bgHeight/2))
    self.bgLayer:addChild(upBg)
    upBg:setOpacity(120)

    local iconSp=medalVoApi:getMedalFragmentIcon(fragmentId,false)
    self.bgLayer:addChild(iconSp)
    iconSp:setAnchorPoint(ccp(0.5,0.5))
    iconSp:setPosition(70,bgHeight - 120)

    local descLb = GetTTFLabelWrap(medalVoApi:getMedalFragmentDesc(fragmentId),G_t4,CCSize(self.bgSize.width - 150, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width/2+10,bgHeight - 65))
    self.bgLayer:addChild(descLb)

    local hadNum = fragmentVo:getNum()--碎片拥有数量
    local needNum = medalVoApi:getComposeCost(fragmentId)--合成所需数量
    local numLb = GetTTFLabel(getlocal("scheduleChapter",{hadNum,needNum}),G_t5)
    numLb:setPosition(ccp(bgWidth/2,bgHeight/2+120))
    self.bgLayer:addChild(numLb)
    if hadNum < needNum then
        numLb:setColor(G_ColorRed)
    end

    --合成
    local function composeFunc(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if hadNum < needNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_compose_notEnought"),30)
            do return end
        end
        
        local function refreshCalback()
            self:close()
        end
        medalVoApi:composeMedal(fragmentId,1,refreshCalback)
    end
    local composeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",composeFunc,1,getlocal("alienWeapon_compose"),25)
    local composeMenu=CCMenu:createWithItem(composeItem)
    composeMenu:setTouchPriority(-(layerNum-1)*20-4)
    composeMenu:setPosition(bgWidth/2,bgHeight/2+50)
    self.bgLayer:addChild(composeMenu)


    local getExpLb = GetTTFLabel(getlocal("accessory_sell_desc"),G_t5)
    getExpLb:setPosition(bgWidth/2,160)
    self.bgLayer:addChild(getExpLb)

    local getNumLb = GetTTFLabel("",G_t4)
    getNumLb:setPosition(bgWidth/2,120)
    self.bgLayer:addChild(getNumLb)
    
    local decomposeItem--分解按钮
    local selectedNumLb
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if count>0 then
            if selectedNumLb then
                selectedNumLb:setString(count)
            end
            getNumLb:setString(getlocal("medal_exp")..":"..FormatNumber(count * medalVoApi:decomposeGet(fragmentId)))
        end
        if decomposeItem then
            decomposeItem:setEnabled(count > 0 and true or false)
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(layerNum-1)*20-5);
    slider:setIsSallow(true);
    
    if hadNum > 0 then
        slider:setMinimumValue(1)
        slider:setMaximumValue(hadNum)
        slider:setValue(1)
    else
        slider:setMinimumValue(0)
        slider:setMaximumValue(0)
        slider:setValue(0)
    end
    slider:setPosition(ccp(bgWidth/2,bgHeight/2 - 100))
    self.bgLayer:addChild(slider)

    local function resetSliderValue(valueNum)
      if valueNum and valueNum >= 0 then
        slider:setValue(valueNum)
      end
    end
    
    local function touchNumBg(object,name,tag)
        if hadNum and hadNum > 0 then
          local numLen = string.len(hadNum)
          smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,layerNum+1,numLen,resetSliderValue,getlocal("youhua_propNum"),getlocal("youhua_setPropNum"))
        end
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(layerNum-1)*20-4)
    numBg:setPosition(bgWidth/2,bgHeight/2 - 40)
    self.bgLayer:addChild(numBg)

    selectedNumLb=GetTTFLabel(math.ceil(slider:getValue()),G_t5)
    selectedNumLb:setPosition(getCenterPoint(numBg))
    numBg:addChild(selectedNumLb)


    local function touchAdd()
      if G_checkClickEnable()==false then
          do
              return
          end
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      slider:setValue(slider:getValue()+1)
    end

    local function touchMinus()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(bgWidth/2 + 200,slider:getPositionY()))
    self.bgLayer:addChild(addSp)
    addSp:setTouchPriority(-(layerNum-1)*20-3)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(ccp(bgWidth/2 - 200,slider:getPositionY()))
    self.bgLayer:addChild(minusSp)
    minusSp:setTouchPriority(-(layerNum-1)*20-3)

    --分解
    local function decomposeFunc(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local selectedNum = math.floor(slider:getValue())
        if selectedNum > 0 then
            local function refreshCalback()
                self:close()
            end
            local function onConfirm()
                medalVoApi:decomposeMedalFragment(fragmentId,selectedNum,refreshCalback)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("medal_fDeCompose_tip",{selectedNum,medalVoApi:getMedalFragmentName(fragmentId)}),nil,layerNum+1)
        end
    end
    decomposeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",decomposeFunc,1,getlocal("decompose"),25)
    local decomposeMenu=CCMenu:createWithItem(decomposeItem)
    decomposeMenu:setTouchPriority(-(layerNum-1)*20-4)
    decomposeMenu:setPosition(bgWidth/2,50)
    self.bgLayer:addChild(decomposeMenu)


    local function touchLuaSpr()
        -- if self.isTouch~=nil then
        --     PlayEffect(audioCfg.mouseClick)
        --     self:close()
        -- end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function medalFragmentSDialog:dispose()
end


