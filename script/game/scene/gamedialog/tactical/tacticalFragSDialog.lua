--战术组件芯片碎片信息小面板
tacticalFragSDialog=smallDialog:new()

function tacticalFragSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.dialogHeight=500
    self.dialogWidth=550
    return nc
end

function tacticalFragSDialog:init(layerNum,fragmentId,doCallBack,btnStr)
	self.layerNum=layerNum
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()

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
    touchDialogBg:setContentSize(G_VisibleSize)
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
    
    local titleLb=GetTTFLabel(getlocal("playerInfo"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-23))
    dialogBg:addChild(titleLb)

    local fIcon = tacticalVoApi:getChipFragmentIconById(fragmentId)
    fIcon:setAnchorPoint(ccp(0.5,1))
    fIcon:setPosition(ccp(90,self.dialogHeight - 60))
    dialogBg:addChild(fIcon)

    local fName,fNameColor = tacticalVoApi:getChipFragmentNameById(fragmentId)
    local fNameLb = GetTTFLabel(fName,20)
    fNameLb:setAnchorPoint(ccp(0,1))
    fNameLb:setPosition(ccp(150,fIcon:getPositionY()))
    dialogBg:addChild(fNameLb)
    fNameLb:setColor(fNameColor)

    local fNum = tacticalVoApi:getChipFragmentNumById(fragmentId)
    local fNumLb = GetTTFLabel(getlocal("ownedGem",{fNum}),G_t5)
    fNumLb:setAnchorPoint(ccp(0,0))
    fNumLb:setPosition(ccp(150,fIcon:getPositionY() - fIcon:getContentSize().height))
    dialogBg:addChild(fNumLb)

    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setContentSize(CCSizeMake(self.dialogWidth-4,fIcon:getPositionY()-fIcon:getContentSize().height-10-120))
    bgSp:setPosition(ccp(self.dialogWidth*0.5,120))
    dialogBg:addChild(bgSp)

    local descLb=GetTTFLabelWrap(getlocal("tactical_chipDesc"),G_t5,CCSizeMake(bgSp:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(ccp(10,bgSp:getContentSize().height*0.5))
    bgSp:addChild(descLb)

    local function onClickFun()
        PlayEffect(audioCfg.mouseClick)
        if doCallBack then
            doCallBack()
        end
        self:close()
    end
    local str1 = getlocal("decompose")
    if btnStr ~= nil then
        str1 = btnStr
    end
    local confirmItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClickFun,2,str1,25)
    local confirmBtn=CCMenu:createWithItem(confirmItem)
    confirmBtn:setPosition(ccp(self.dialogWidth*0.5,60))
    confirmBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    dialogBg:addChild(confirmBtn)
        
    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function tacticalFragSDialog:dispose()
    self.dialogHeight = nil
    self.dialogWidth = nil
    self = nil
end
