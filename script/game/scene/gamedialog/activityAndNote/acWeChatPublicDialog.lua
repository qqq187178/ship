
-- 关注微信公众号 （每日）
acWeChatPublicDialog=commonDialog:new()

function acWeChatPublicDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.jpgList = {}


    return nc
end

function acWeChatPublicDialog:initTableView()

    self.panelLineBg:setVisible(false)

    if base.weChatPublicSwitch==1 then
        self:initContent1()
    elseif base.weChatPublicSwitch==2 then
        self:initContent2()
    end
    
end

-- 第1版公众号内容
function acWeChatPublicDialog:initContent1()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgName = "public/acWeChatPublic/acWeChatPublic_bg.jpg" 
    local jpgBgSp = CCSprite:create(jpgName)
    jpgBgSp:setAnchorPoint(ccp(0.5,1))
    jpgBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
    self.bgLayer:addChild(jpgBgSp)
    table.insert(self.jpgList,jpgName)

    jpgName = "public/acWeChatPublic/acWeChatPublic_black.jpg" 
    local contentBgSp = CCSprite:create(jpgName)
    contentBgSp:setAnchorPoint(ccp(0.5,0))
    contentBgSp:setPosition(G_VisibleSizeWidth/2,G_is5x(70,30))
    self.bgLayer:addChild(contentBgSp)
    table.insert(self.jpgList,jpgName)

    local posXTb = G_getIconSequencePosx(2,175,contentBgSp:getContentSize().width/2,3)
    for k=1,3 do
        jpgName = "public/acWeChatPublic/acWeChatPublic_reward"..k..".jpg" 
        local iconSp = CCSprite:create(jpgName)
        iconSp:setAnchorPoint(ccp(0.5,1))
        iconSp:setPosition(posXTb[k],contentBgSp:getContentSize().height-82)
        contentBgSp:addChild(iconSp)
        table.insert(self.jpgList,jpgName)

        local angleSp = CCSprite:createWithSpriteFrameName("acWeChatPublic_angle.png")
        angleSp:setAnchorPoint(ccp(1,1))
        angleSp:setPosition(iconSp:getContentSize().width,iconSp:getContentSize().height)
        iconSp:addChild(angleSp)

        local angleLb = GetTTFLabel(getlocal("acWeChatPublic_angle"..k),16)
        angleLb:setAnchorPoint(ccp(0.5,0.5))
        angleLb:setPosition(49,50)
        angleLb:setRotation(47.5)
        angleSp:addChild(angleLb,1)

        local nameLb = GetTTFLabelWrap(getlocal("acWeChatPublic_reward"..k),22,CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        nameLb:setAnchorPoint(ccp(0.5,0))
        nameLb:setPosition(iconSp:getContentSize().width/2,12)
        iconSp:addChild(nameLb,1)
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local subTitleLb = GetTTFLabelWrap(getlocal("acWeChatPublic_subTitle"),25,CCSizeMake(220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    subTitleLb:setAnchorPoint(ccp(0.5,0.5))
    subTitleLb:setPosition(contentBgSp:getContentSize().width/2,contentBgSp:getContentSize().height-50)
    contentBgSp:addChild(subTitleLb)

    local fontLb1 = GetTTFLabel(getlocal("acWeChatPublic_word1"),22)
    fontLb1:setAnchorPoint(ccp(0.5,0))
    fontLb1:setPosition(contentBgSp:getContentSize().width/2,200)
    contentBgSp:addChild(fontLb1)

    local weChatIconSp = CCSprite:createWithSpriteFrameName("acWeChatPublic_miniIcon.png")
    weChatIconSp:setAnchorPoint(ccp(1,0.5))
    weChatIconSp:setPosition(fontLb1:getPositionX()-fontLb1:getContentSize().width/2-5,fontLb1:getPositionY()+fontLb1:getContentSize().height/2)
    contentBgSp:addChild(weChatIconSp)

    local fontLb2 = GetTTFLabelWrap(getlocal("acWeChatPublic_word2"),22,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    fontLb2:setAnchorPoint(ccp(0.5,1))
    fontLb2:setPosition(contentBgSp:getContentSize().width/2,150)
    contentBgSp:addChild(fontLb2)

    local fontLb3 = GetTTFLabelWrap(getlocal("acWeChatPublic_word3"),22,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    fontLb3:setAnchorPoint(ccp(0.5,0))
    fontLb3:setPosition(contentBgSp:getContentSize().width/2,15)
    contentBgSp:addChild(fontLb3)

    local fontLb4 = GetTTFLabelWrap(getlocal("acWeChatPublic_content"),22,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    fontLb4:setAnchorPoint(ccp(0.5,0.5))
    fontLb4:setPosition(275,175)
    fontLb4:setColor(G_subTitleColor)
    contentBgSp:addChild(fontLb4)

    local function copyHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        G_copyToClipboard(getlocal("acWeChatPublic_contentEn"))
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acWeChatPublic_copySuccess"),28)
    end
    local copyItem=GetButtonItem("acWeChatPublic_btn.png","acWeChatPublic_btnDown.png","acWeChatPublic_btnDown.png",copyHandler,nil,getlocal("acWeChatPublic_copy"),G_getLS(23,20))
    copyItem:setAnchorPoint(ccp(0.5,0.5))
    copyItem:setPosition(contentBgSp:getContentSize().width/2,80)

    local btnMenu = CCMenu:createWithItem(copyItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    btnMenu:setPosition(ccp(0,0))
    contentBgSp:addChild(btnMenu)
end

-- 第2版公众号内容
function acWeChatPublicDialog:initContent2()

    local path = "public/acWeChatPublic/"
    local picName = "acWeChatPublic2_bg.jpg"
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create(path..picName)
    jpgBgSp:setAnchorPoint(ccp(0.5,1))
    jpgBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
    self.bgLayer:addChild(jpgBgSp)
    table.insert(self.jpgList,path..picName)

    picName = "acWeChatPublic_black.jpg"
    local contentBgSp = CCSprite:create(path..picName)
    contentBgSp:setAnchorPoint(ccp(0.5,0))
    contentBgSp:setPosition(G_VisibleSizeWidth/2,G_is5x(70,30))
    self.bgLayer:addChild(contentBgSp)
    table.insert(self.jpgList,path..picName)

    picName = "acWeChatPublic2_font.png"
    local fontSp = CCSprite:create(path..picName)
    fontSp:setAnchorPoint(ccp(0.5,0))
    fontSp:setPosition(G_VisibleSizeWidth/2,contentBgSp:getPositionY()+contentBgSp:getContentSize().height+20)
    self.bgLayer:addChild(fontSp)
    table.insert(self.jpgList,path..picName)

    local posXTb = G_getIconSequencePosx(2,175,contentBgSp:getContentSize().width/2,3)
    for k=1,3 do

        local angleStr
        local nameStr
        if k==1 then
            nameStr = getlocal("acWeChatPublic_reward"..k.."2")
            angleStr = getlocal("acWeChatPublic_angle"..k.."2")
            picName = "acWeChatPublic_reward"..k.."2.jpg" 
        else
            nameStr = getlocal("acWeChatPublic_reward"..k)
            angleStr = getlocal("acWeChatPublic_angle"..k)
            picName = "acWeChatPublic_reward"..k..".jpg" 
        end

        local iconSp = CCSprite:create(path..picName)
        iconSp:setAnchorPoint(ccp(0.5,1))
        iconSp:setPosition(posXTb[k],contentBgSp:getContentSize().height-82)
        contentBgSp:addChild(iconSp)
        table.insert(self.jpgList,path..picName)

        local angleSp = CCSprite:createWithSpriteFrameName("acWeChatPublic_angle.png")
        angleSp:setAnchorPoint(ccp(1,1))
        angleSp:setPosition(iconSp:getContentSize().width,iconSp:getContentSize().height)
        iconSp:addChild(angleSp)

        local angleLb = GetTTFLabel(angleStr,16)
        angleLb:setAnchorPoint(ccp(0.5,0.5))
        angleLb:setPosition(49,50)
        angleLb:setRotation(47.5)
        angleSp:addChild(angleLb,1)
        
        local nameLb = GetTTFLabelWrap(nameStr,22,CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        nameLb:setAnchorPoint(ccp(0.5,0))
        nameLb:setPosition(iconSp:getContentSize().width/2,12)
        iconSp:addChild(nameLb,1)
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local subTitleLb = GetTTFLabelWrap(getlocal("acWeChatPublic_subTitle2"),25,CCSizeMake(220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    subTitleLb:setAnchorPoint(ccp(0.5,0.5))
    subTitleLb:setPosition(contentBgSp:getContentSize().width/2,contentBgSp:getContentSize().height-50)
    contentBgSp:addChild(subTitleLb)

    local fontLb1 = GetTTFLabel(getlocal("acWeChatPublic_word1"),22)
    fontLb1:setAnchorPoint(ccp(0.5,0))
    fontLb1:setPosition(contentBgSp:getContentSize().width/2,200)
    contentBgSp:addChild(fontLb1)

    local weChatIconSp = CCSprite:createWithSpriteFrameName("acWeChatPublic_miniIcon.png")
    weChatIconSp:setAnchorPoint(ccp(1,0.5))
    weChatIconSp:setPosition(fontLb1:getPositionX()-fontLb1:getContentSize().width/2-5,fontLb1:getPositionY()+fontLb1:getContentSize().height/2)
    contentBgSp:addChild(weChatIconSp)

    -- local fontLb2 = GetTTFLabelWrap(getlocal("acWeChatPublic_word2"),22,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    -- fontLb2:setAnchorPoint(ccp(0.5,1))
    -- fontLb2:setPosition(contentBgSp:getContentSize().width/2,150)
    -- contentBgSp:addChild(fontLb2)

    local fontLb3 = GetTTFLabelWrap(getlocal("acWeChatPublic_word32"),22,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    fontLb3:setAnchorPoint(ccp(0.5,0))
    fontLb3:setPosition(contentBgSp:getContentSize().width/2,15)
    contentBgSp:addChild(fontLb3)

    local fontLb4 = GetTTFLabelWrap(getlocal("acWeChatPublic_content"),22,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    fontLb4:setAnchorPoint(ccp(0.5,0.5))
    fontLb4:setPosition(275,175)
    fontLb4:setColor(G_subTitleColor)
    contentBgSp:addChild(fontLb4)

    local function copyHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        G_copyToClipboard(getlocal("acWeChatPublic_contentEn"))
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acWeChatPublic_copySuccess"),28)
    end
    local copyItem=GetButtonItem("acWeChatPublic_btn.png","acWeChatPublic_btnDown.png","acWeChatPublic_btnDown.png",copyHandler,nil,getlocal("acWeChatPublic_copy"),G_getLS(23,20))
    copyItem:setAnchorPoint(ccp(0.5,0.5))
    copyItem:setPosition(contentBgSp:getContentSize().width/2,112)

    local btnMenu = CCMenu:createWithItem(copyItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    btnMenu:setPosition(ccp(0,0))
    contentBgSp:addChild(btnMenu)
end

function acWeChatPublicDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    for k,v in pairs(self.jpgList) do
        spriteController:removeTexture(v)
    end
    self.jpgList = nil

    self = nil

end
