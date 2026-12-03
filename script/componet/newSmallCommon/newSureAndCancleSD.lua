-- 确定或取消小面板 分布式引导跳过使用
newSureAndCancleSD=newSmallDialog:new()

function newSureAndCancleSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function newSureAndCancleSD:init(params)
    -- 初始化参数
    self.layerNum = params.layerNum
    
    self.bgLayer = LuaCCSprite:createWithSpriteFrameName("newOtherGuide_Bg.png",function()end)
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 2)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)

    local centerLb = GetTTFLabelWrap(params.centerStr,G_getLS(G_t5,18),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    centerLb:setAnchorPoint(ccp(0.5,0.5))
    centerLb:setPosition(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2+55)
    self.bgLayer:addChild(centerLb)

    if params.redCenterStr then
        G_addWrapLb(self.bgLayer, ccp(self.bgLayer:getContentSize().width/2,G_getPy(centerLb)-G_getH(centerLb)/2-5), params.redCenterStr, G_getLS(G_t5,18), G_SW-100, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", fColor=G_ColorRedFlower})
    end

    local function comfirmHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
        if params.confirmFunc then
            params.confirmFunc()
        end
    end
    local comfirmItem = GetButtonItem6("newUI_btn5.png",comfirmHandler,getlocal("confirm"),G_getLS(20,16))
    comfirmItem:setPosition(G_VisibleSizeWidth/4,55)

    local function cancleHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
        if params.cancleFunc then
            params.cancleFunc()
        end
    end
    local cancleItem = GetButtonItem6("newUI_btn4.png",cancleHandler,getlocal("cancel"),G_getLS(20,16))
    cancleItem:setPosition(G_VisibleSizeWidth*3/4,55)

    local btnMenu = CCMenu:createWithItem(comfirmItem)
    btnMenu:addChild(cancleItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),params.noTouch and function()end or close)
    touchDialogBg:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(220)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self:show()
end




