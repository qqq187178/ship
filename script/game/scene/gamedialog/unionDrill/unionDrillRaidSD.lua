-- 联合军演扫荡界面
unionDrillRaidSD=newSmallDialog:new()

function unionDrillRaidSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function unionDrillRaidSD:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if tolua.cast(self.contentBg, "CCSprite") == nil then
        do return end
    end

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp =CCSprite:create("public/unionDrill/unionDrill_raid_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(bgWidth/2, bgHeight)
    jpgBgSp:setScale(bgWidth/jpgBgSp:getContentSize().width)
    self.contentBg:addChild(jpgBgSp)

    local curMaxDiffLb = GetTTFLabelWrap(getlocal("unionDrill_raidMaxDiff"), G_getLS(26, 22), CCSizeMake(bgWidth - 50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    curMaxDiffLb:setAnchorPoint(ccp(0.5, 1))
    curMaxDiffLb:setPosition(bgWidth/2, bgHeight - 80)
    curMaxDiffLb:setColor(G_orangeBtnColor)
    self.contentBg:addChild(curMaxDiffLb, 2)

    local maxDiff = unionDrillVoApi:getUnlockFubenDiff()
    local diffLb = GetTTFLabelWrap(getlocal("unionDrill_diff" .. maxDiff), G_getLS(24, 20), CCSizeMake(curMaxDiffLb:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    diffLb:setAnchorPoint(ccp(0.5, 1))
    diffLb:setPosition(curMaxDiffLb:getPositionX(), curMaxDiffLb:getPositionY() - curMaxDiffLb:getContentSize().height - 15)
    self.contentBg:addChild(diffLb, 2)

    local descLb = GetTTFLabelWrap(getlocal("unionDrill_raidDesc"), G_getLS(20, 16), CCSizeMake(curMaxDiffLb:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(0.5, 0))
    descLb:setPosition(curMaxDiffLb:getPositionX(), bgHeight - 270)
    self.contentBg:addChild(descLb, 2)

    local function raidHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if unionDrillVoApi:checkRaidFlag() == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_raidPrompt1"),28)
            do return end
        end
        unionDrillVoApi:raidHandler()
    end
    local raidItem = GetButtonItem6("newUI_btn2.png", raidHandler, getlocal("unionDrill_raidBtn"), G_getLS(20, 16))
    raidItem:setPosition(bgWidth / 2, bgHeight - 345)

    local btnMenu = CCMenu:createWithItem(raidItem)
    btnMenu:setPosition(0, 0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(btnMenu)
end

