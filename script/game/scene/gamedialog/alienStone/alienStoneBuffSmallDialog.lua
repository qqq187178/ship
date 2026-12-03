-- 异星宝石信息面板
alienStoneBuffSmallDialog=smallDialog:new()

function alienStoneBuffSmallDialog:new(operateType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight=475
    nc.dialogWidth=500

    return nc
end

function alienStoneBuffSmallDialog:init(layerNum,wIdx)
    self.layerNum=layerNum
    local function nilFunc()
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("aw_stone_buff_title"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local selectBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-160))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5,1))
    selectBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-60))
    dialogBg:addChild(selectBg)

    local descFontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        descFontSize = 20
    end
    local descLb = GetTTFLabelWrap(getlocal("aw_stone_buff_info"),descFontSize,CCSizeMake(selectBg:getContentSize().width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(dialogBg:getContentSize().width/2,50) 
    dialogBg:addChild(descLb)

    local grayColor = ccc3(112,148,163)
    local greenColor = ccc3(75,226,125)

    -- 当前选中的超级武器
    local wID = alienWeaponVoApi:getWeaponWearForShow(wIdx)
    -- 共振等级
    local buffLevel = alienWeaponStoneVoApi:getStoneBuffLevel(wID)
    -- 共振加成
    local effectValueTb = alienWeaponStoneVoApi:getStoneBuffEffect()
    -- 共振有3个不同效果
    for k=1,3 do

        local buffIconSp = CCSprite:createWithSpriteFrameName("alien_stone_buff_icon_"..k..".png")
        buffIconSp:setPosition(85,selectBg:getContentSize().height-20-buffIconSp:getContentSize().height*0.5-(k-1)*(buffIconSp:getContentSize().height+30))
        selectBg:addChild(buffIconSp)

        local buffLb = GetTTFLabelWrap(getlocal("aw_stone_buff_desc",{k*3,(effectValueTb[k]*100).."%%"}),22,CCSizeMake(selectBg:getContentSize().width-buffIconSp:getPositionX()-buffIconSp:getContentSize().width/2-55,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        buffLb:setAnchorPoint(ccp(0,0.5))
        buffLb:setPosition(buffIconSp:getPositionX()+buffIconSp:getContentSize().width/2+15,buffIconSp:getPositionY())
        if buffLevel==k then
            buffLb:setColor(greenColor)
        else
            buffLb:setColor(grayColor)
        end
        selectBg:addChild(buffLb)
    end

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

