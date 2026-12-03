--指挥官勋章经验道具使用界面
medalExpSDialog=smallDialog:new()

function medalExpSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function medalExpSDialog:init(propId,layerNum)
    self.layerNum=layerNum
    local propVo = medalVoApi:getMedalPropVo(propId)

    local function touchDialog()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touchDialog)
    self.dialogLayer=CCLayer:create()

    local bgWidth,bgHeight=500,400
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);


    local iconSp=medalVoApi:getMedalPropIcon(propId,false)
    if iconSp then
        self.bgLayer:addChild(iconSp)
        iconSp:setAnchorPoint(ccp(0.5,0.5))
        iconSp:setPosition(80,bgHeight - 80)
    end
    
    local nameStr = getlocal("medal_name_"..propId)
    local desc = getlocal("medal_desc_"..propId)
    local lbName=GetTTFLabelWrap(nameStr,G_t5,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lbName:setPosition(140,bgHeight-50)
    lbName:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(lbName)
    lbName:setColor(G_textColor)

    if propVo then
        local lbNum = GetTTFLabel(getlocal("propInfoNum",{propVo:getNum()}),G_t6)
        lbNum:setPosition(140,bgHeight-100)
        lbNum:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(lbNum)
    end

    local lbDescription=GetTTFLabelWrap(desc,G_t6,CCSize(bgWidth - 60, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lbDescription:setPosition(30,200)
    lbDescription:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(lbDescription)

    local function useFunc(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function refreshCalback()
            self:close()
        end
        medalVoApi:useProp(propId,refreshCalback)
    end
    local useItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",useFunc,1,getlocal("use"),25)
    local useMenu=CCMenu:createWithItem(useItem)
    useMenu:setTouchPriority(-(layerNum-1)*20-4)
    self.bgLayer:addChild(useMenu)
    useMenu:setPosition(bgWidth/2,60)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function medalExpSDialog:dispose()
end


