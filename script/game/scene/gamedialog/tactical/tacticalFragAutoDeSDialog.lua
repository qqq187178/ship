--战术组件芯片碎片自动分解小面板
tacticalFragAutoDeSDialog=smallDialog:new()

function tacticalFragAutoDeSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=400
    self.dialogWidth=550
    return nc
end

function tacticalFragAutoDeSDialog:init(layerNum,autoGet,doCallBack)
	self.layerNum=layerNum
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()

    local mNum=SizeOfTable(autoGet)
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
        if doCallBack then
            doCallBack()
        end
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	local closeBtn = CCMenu:createWithItem(closeBtnItem)
	closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
	dialogBg:addChild(closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("tactical_chip_fragment_autoSell"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-23))
    dialogBg:addChild(titleLb)

    local sellDesc2=GetTTFLabelWrap(getlocal("tactical_chip_fragment_autoSellDesc"),G_t15,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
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

    for i=1,mNum do
        local item = autoGet[i]
        local mIcon=G_getItemIcon(item,80)
        mIcon:setPosition(posX,posY)
        bgSp:addChild(mIcon)

        local nameLb=GetTTFLabelWrap(item.name,G_t4,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setPosition(ccp(posX+50,posY+35))
        bgSp:addChild(nameLb)

        local numLb=GetTTFLabel("x"..FormatNumber(item.num),G_t5)
        numLb:setAnchorPoint(ccp(0,0))
        numLb:setPosition(ccp(nameLb:getPositionX(),posY-35))
        bgSp:addChild(numLb)
        
        if(i%2==0)then
            posX=60
            posY=posY-100
        else
            posX=self.dialogWidth/2+50
        end
    end
    
    local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",close,2,getlocal("confirm"),25)
    local okBtn=CCMenu:createWithItem(okItem)
    okBtn:setPosition(ccp(size.width*0.5,60))
    okBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    dialogBg:addChild(okBtn)
        
    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function tacticalFragAutoDeSDialog:dispose()
    self.dialogHeight = nil
    self.dialogWidth = nil
    self = nil
end
