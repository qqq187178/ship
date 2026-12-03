-- 火焰岛 军团集结 创建队伍
allianceGatherCreateSD = smallDialog:new()
function allianceGatherCreateSD:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 580
    nc.dialogHeight = 550

    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")
    return nc
end

function allianceGatherCreateSD:init(layerNum,closeCallBack)
    
    self.layerNum = layerNum

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("fireLand_aGather_time"), G_getLS(22,18))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    titleLb:setColor(ccc3(183,247,255))
    self.bgLayer:addChild(titleLb, 2)

    local allianceSp,aIcon = allianceFlagVoApi:getCurFlagAndIcon(nil,nil,true,true)
    aIcon:setAnchorPoint(ccp(0.5,0.5))
    aIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
    allianceSp:addChild(aIcon,1)

    allianceSp:setAnchorPoint(ccp(0,1))
    allianceSp:setPosition(35,self.dialogHeight-100)
    allianceSp:setScale(0.7)
    self.bgLayer:addChild(allianceSp)

    local labelViewPosX = allianceSp:getPositionX()+allianceSp:getContentSize().width*allianceSp:getScale()+35
    local labelViewPosY = allianceSp:getPositionY()-allianceSp:getContentSize().height*allianceSp:getScale()
    G_addLabelView(self.bgLayer, self.layerNum, 
        ccp(labelViewPosX,labelViewPosY), 
        CCSizeMake(self.dialogWidth-15-labelViewPosX,allianceSp:getContentSize().height*allianceSp:getScale()), 
        getlocal("fireLand_aGather_timeDesc"), {fontsize=G_getLS(22,18)})

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,110))
    contentBg:setPosition(self.dialogWidth / 2, labelViewPosY-20)
    self.bgLayer:addChild(contentBg)

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    local tagOffset = 1000

    local selectText = 0

    local checkBoxList = {}

    local function selectHandler(flag)
        selectText = flag
        for k,v in pairs(checkBoxList) do
            if k==flag then
                v:setVisible(true)
            else
                v:setVisible(false)
            end
        end
    end

    local function onSelect(object,fn,tag)
        PlayEffect(audioCfg.mouseClick)
        local text=tag-tagOffset
        if text~=selectText then
            selectHandler(text)
        end
    end

    local timeCfg = fireLandVoApi:getConfig("massTime")
    local timeNum = #timeCfg
    local cellSize = 180
    local posXTb = G_getIconSequencePosx(1,cellSize,35+cellSize/2,timeNum)
    for idx=1,timeNum do

        local background=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),onSelect)
        background:setTouchPriority(-(layerNum-1)*20-3)
        background:setContentSize(CCSizeMake(cellSize,bgHeight))
        background:setPosition(posXTb[idx],bgHeight/2)
        background:setTag(tagOffset+idx)
        background:setOpacity(0)
        contentBg:addChild(background)

        local uncheckBox=CCSprite:createWithSpriteFrameName("alien_stone_check_bg.png")
        uncheckBox:setPosition(25,bgHeight/2)
        background:addChild(uncheckBox)

        local checkBox=CCSprite:createWithSpriteFrameName("alien_stone_check_flag.png")
        checkBox:setPosition(uncheckBox:getPositionX(),bgHeight/2)
        checkBox:setVisible(false)
        background:addChild(checkBox)
        checkBoxList[idx]=checkBox

        local textLb = GetTTFLabelWrap(getlocal("activity_fundsRecruit_time",{math.floor(timeCfg[idx]/60)}),G_getLS(G_t4,16),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        textLb:setAnchorPoint(ccp(0.5,0.5))
        textLb:setPosition(100,bgHeight/2)
        textLb:setColor(G_subTitleColor)
        background:addChild(textLb)

        -- 默认选择第一个
        if idx==1 then
            onSelect(nil,nil,tagOffset+idx)
        end
    end

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.dialogWidth - 3, self.dialogHeight+2)
    
    -- 创建
    local function needHandler()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        if closeCallBack then
            closeCallBack(selectText)
        end
    end
    local needItem = GetButtonItem("ac_common_btn1.png", "ac_common_btn2.png", "ac_common_btn2.png", needHandler, 2, getlocal("fireLand_aGather_btn"), G_getLS(22,16))
    needItem:setAnchorPoint(ccp(0.5, 0.5))
    needItem:setPosition(self.dialogWidth/2, 65)

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:addChild(needItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

function allianceGatherCreateSD:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil

    self = nil

    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
    
end
