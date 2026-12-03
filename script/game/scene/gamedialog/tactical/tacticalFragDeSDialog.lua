--战术组件芯片碎片分解小面板
tacticalFragDeSDialog=smallDialog:new()

function tacticalFragDeSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=400
    self.dialogWidth=550
    self.selectNum=nil
    self.fragmentId=nil     --芯片碎片ID
    self.doCallBack = nil   --完成分解后的回调
    return nc
end

function tacticalFragDeSDialog:init(layerNum,tcfId,doCallBack)
	self.layerNum=layerNum
    self.parent=parent
    self.fragmentId=tcfId
    self.doCallBack=doCallBack
    local maxNum = tacticalVoApi:getChipFragmentNumById(self.fragmentId)

	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    
    local sellGet=tacticalVoApi:sellFragmentCanGet(self.fragmentId)
    sellGet=FormatItem(sellGet)

    local mNum=SizeOfTable(sellGet)
    self.dialogHeight=360 + math.ceil(mNum/2) * 100

    local size=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(size)
    self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true);

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	local closeBtn = CCMenu:createWithItem(closeBtnItem)
	closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
	dialogBg:addChild(closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("tactical_chip_fragment_fenjie"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-23))
    dialogBg:addChild(titleLb)

    local sellDesc2=GetTTFLabelWrap(getlocal("tactical_decomposeTitle"),G_t15,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    sellDesc2:setAnchorPoint(ccp(0,1))
    sellDesc2:setPosition(ccp(20,self.dialogHeight-60))
    dialogBg:addChild(sellDesc2)

    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setContentSize(CCSizeMake(self.dialogWidth-4,sellDesc2:getPositionY()-sellDesc2:getContentSize().height-10-120))
    bgSp:setPosition(ccp(self.dialogWidth/2,120))
    dialogBg:addChild(bgSp)
    
    local posX=60
    local posY=bgSp:getContentSize().height - 50

    local numLbTb = {}
    for i=1,mNum do
        local item = sellGet[i]
        local mIcon=G_getItemIcon(item,80)
        mIcon:setPosition(posX,posY)
        bgSp:addChild(mIcon)

        local nameLb=GetTTFLabelWrap(item.name,G_t4,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setPosition(ccp(posX+50,posY+35))
        bgSp:addChild(nameLb)

        local numLb=GetTTFLabel("x"..FormatNumber(item.num * maxNum),G_t5)
        numLb:setAnchorPoint(ccp(0,0))
        numLb:setPosition(ccp(nameLb:getPositionX(),posY-35))
        bgSp:addChild(numLb)

        numLbTb[i] = numLb

        if(i%2==0)then
            posX=60
            posY=posY-100
        else
            posX=self.dialogWidth/2+50
        end
    end


    local selectedNumLb
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if count>0 then
            self.selectNum = count
            if selectedNumLb then
                selectedNumLb:setString(count)
            end
            for i=1,mNum do
                local item = sellGet[i]
                local numLb = numLbTb[i]
                if item and numLb then
                    numLb:setString("x"..FormatNumber(item.num * count))
                end
            end
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-5);
    slider:setIsSallow(true);
    
    if maxNum > 0 then
        slider:setMinimumValue(1)
        slider:setMaximumValue(maxNum)
        slider:setValue(maxNum)
    else
        slider:setMinimumValue(0)
        slider:setMaximumValue(0)
        slider:setValue(0)
    end
    slider:setPosition(ccp(self.dialogWidth/2,150))
    self.bgLayer:addChild(slider)

    local function resetSliderValue(valueNum)
      if valueNum and valueNum >= 0 then
        slider:setValue(valueNum)
      end
    end
    
    local function touchNumBg(object,name,tag)
        if maxNum and maxNum > 0 then
          local numLen = string.len(maxNum)
          smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("tactical_input_title"),getlocal("tactical_input_desc"))
        end
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-4)
    numBg:setPosition(self.dialogWidth/2,slider:getPositionY() + 60)
    dialogBg:addChild(numBg)

    selectedNumLb=GetTTFLabel(maxNum,G_t5)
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
    addSp:setPosition(ccp(self.dialogWidth/2 + 200,slider:getPositionY()))
    dialogBg:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-3)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(ccp(self.dialogWidth/2 - 200,slider:getPositionY()))
    dialogBg:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-3)


    local function onClickCancel()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local cancelItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickCancel,2,getlocal("cancel"),25)
    local cancelBtn=CCMenu:createWithItem(cancelItem);
    cancelBtn:setPosition(ccp(size.width-120,60))
    cancelBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    dialogBg:addChild(cancelBtn)

    local function onClickSell()
        PlayEffect(audioCfg.mouseClick)
        local function callback()
            if self.doCallBack then
                self:doCallBack()
            end
            self:close()
        end
        if self.selectNum and self.selectNum > 0 then
            tacticalVoApi:sellChipFragment(self.fragmentId,self.selectNum,callback)
        end
    end
    self.confirmItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClickSell,2,getlocal("confirm"),25)
    local confirmBtn=CCMenu:createWithItem(self.confirmItem);
    confirmBtn:setPosition(ccp(120,60))
    confirmBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    dialogBg:addChild(confirmBtn)
        
    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function tacticalFragDeSDialog:dispose()
    self.dialogHeight = nil
    self.dialogWidth = nil
    self.selectNum = nil
    self.fragmentId = nil
    self.doCallBack = nil
    self = nil
end
