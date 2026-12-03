--闹元宵返利卡使用小面板
acNyxPropUseSDialog=smallDialog:new()

function acNyxPropUseSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    -- spriteController:addPlist("boatImage/mainUi/rechargeNewUI.plist")
    -- spriteController:addTexture("boatImage/mainUi/rechargeNewUI.pvr.ccz")
    spriteController:addPlist("public/aczglb.plist")
    spriteController:addTexture("public/aczglb.png")
    return nc
end

function acNyxPropUseSDialog:init(pId,layerNum)
    self.layerNum=layerNum
    self.isUseAmi=true
    local function touchHandler()
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.bgLayer = LuaCCSprite:createWithFileName("public/ac_nyx_smallBg.jpg",touchHandler)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.dialogLayer=CCLayer:create()

    local bgWidth,bgHeight=self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-3)
    self.dialogLayer:setBSwallowsTouches(true);

    local pCfg = propCfg[pId]
    local rebateCfg = pCfg.useGetRebate
    local mPrice,gold,mType = G_getPriceBySection(rebateCfg[1])
    local priceStr =getlocal("buyGemsPrice2",{mType,mPrice})
    if G_isKakao()==true then
        priceStr =getlocal("buyGemsPrice2",{mPrice,mType})
    end

    local titleStr=getlocal("ac_nyx_prop_name",{priceStr})
    local descStr = getlocal("ac_nyx_prop_desc",{rebateCfg[2] * 100})
    local nameLb=GetTTFLabelWrap(titleStr,G_t2,CCSizeMake(bgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    nameLb:setPosition(bgWidth * 0.5,bgHeight-34)
    self.bgLayer:addChild(nameLb)

    local rechargeBg=CCSprite:createWithSpriteFrameName("rechargeNormalBg.png")
    rechargeBg:setAnchorPoint(ccp(0.5,1))
    rechargeBg:setPosition(ccp(bgWidth * 0.5,bgHeight-80))
    self.bgLayer:addChild(rechargeBg)

    local buyGemsPrice=GetTTFLabel(priceStr,G_t11)
    buyGemsPrice:setAnchorPoint(ccp(0.5,0.5))
    buyGemsPrice:setPosition(ccp(rechargeBg:getContentSize().width/2,28))
    rechargeBg:addChild(buyGemsPrice,1)

    local buyGemsNum=GetBMLabel(gold.."+"..math.ceil(gold * rebateCfg[2]),G_GoldFontSrc2,22)
    buyGemsNum:setAnchorPoint(ccp(0.5,0.5))
    buyGemsNum:setPosition(ccp(rechargeBg:getContentSize().width/2,70))
    rechargeBg:addChild(buyGemsNum,1)
    buyGemsNum:setScale(0.8)

    local cheapIcon = CCSprite:createWithSpriteFrameName("rechargeYellowTip.png")
    cheapIcon:setAnchorPoint(ccp(1,1))
    cheapIcon:setPosition(ccp(rechargeBg:getContentSize().width,rechargeBg:getContentSize().height))
    rechargeBg:addChild(cheapIcon)
    
    local cheapStr=GetTTFLabel(getlocal("ac_nyx_rebate"),G_getLS(G_textSize,15))
    cheapStr:setAnchorPoint(ccp(0.5,0.5))
    cheapStr:setPosition(ccp(58,90))
    cheapIcon:addChild(cheapStr,1)
    cheapStr:setColor(G_ColorYellow)

    local num = math.floor(rebateCfg[2] * 100)
    local scale=0.8
    local spPic="ac_zglb_yellow"
    local len = string.len(num)
    local sx = 75 - ((len-1) * 18) * 0.5
    for i=1,len do
        local picStr=spPic..string.sub(num, i, i)..".png"
        local sp2=G_addSp(cheapIcon, ccp(sx,62), picStr, {anchorCcp=ccp(0.5,0.5),scale=scale})
        sx = sx + 18
    end

    local sp=G_addSp(cheapIcon, ccp(88,33), spPic.."11.png", {anchorCcp=ccp(0.5,0.5),scale=scale})
    
    local descLb=GetTTFLabelWrap(descStr,20,CCSizeMake(bgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(bgWidth * 0.5,155)--rechargeBg:getPositionY() - rechargeBg:getContentSize().height-20
    self.bgLayer:addChild(descLb)

    local function doHandler()
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/config/gameconfig/zgmatchCfg"
        local parStr=(zgmatchCfg.rebate+rebateCfg[1]-1)
        parStr=parStr.."_"..pId
        G_goZeroPay(rebateCfg[1],parStr,self.layerNum+1)
        self:close()
    end
    local doItem=GetButtonItem("common_ly_btn2.png","common_ly_btnDown2.png","common_ly_btnDown2.png",doHandler,nil,priceStr,G_getLS(20,18),11)
    local doMenu=CCMenu:createWithItem(doItem)
    doMenu:setPosition(ccp(bgWidth*0.5,50))
    doMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(doMenu)

    local doLb = tolua.cast(doItem:getChildByTag(11),"CCLabelTTF")
    if doLb then
        doLb:setColor(G_PropertyColor29)
    end

    local function touchLuaSpr()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function acNyxPropUseSDialog:dispose()
    -- spriteController:removePlist("boatImage/mainUi/rechargeNewUI.plist")
    -- spriteController:removeTexture("boatImage/mainUi/rechargeNewUI.pvr.ccz")
    spriteController:removePlist("public/aczglb.plist")
    spriteController:removeTexture("public/aczglb.png")
    self = nil
end


