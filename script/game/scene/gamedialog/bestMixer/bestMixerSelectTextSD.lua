-- 极品融合器 需求选择文字
bestMixerSelectTextSD = smallDialog:new()
function bestMixerSelectTextSD:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 580
    nc.dialogHeight = 620

    return nc
end

function bestMixerSelectTextSD:init(layerNum,closeCallBack)
    
    self.layerNum = layerNum

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("bestMixer_need_title"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local cellHeight = 100
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setContentSize(CCSize(self.dialogWidth - 4,cellHeight*4+20))
    contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight-60))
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

    for idx=1,4 do

        local background=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),onSelect)
        background:setTouchPriority(-(layerNum-1)*20-3)
        background:setAnchorPoint(ccp(0,0))
        background:setContentSize(CCSizeMake(bgWidth,cellHeight))
        background:setPosition(0,bgHeight-idx*cellHeight)
        background:setTag(tagOffset+idx)
        background:setOpacity(0)
        contentBg:addChild(background)

        local uncheckBox=CCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png")
        uncheckBox:setPosition(50,cellHeight/2)
        background:addChild(uncheckBox)

        local checkBox=CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")
        checkBox:setPosition(uncheckBox:getPositionX(),cellHeight/2)
        checkBox:setVisible(false)
        background:addChild(checkBox)
        checkBoxList[idx]=checkBox

        local textLb = GetTTFLabelWrap(getlocal("bestMixer_need_word"..idx),G_t4,CCSizeMake(bgWidth-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        textLb:setAnchorPoint(ccp(0,0.5))
        textLb:setPosition(100,cellHeight/2)
        background:addChild(textLb)

        local lineSp=LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
        lineSp:setContentSize(CCSizeMake(bgWidth-10,lineSp:getContentSize().height))
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(bgWidth/2,0)
        background:addChild(lineSp)

        -- 默认选择白装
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
    
    -- 我要
    local function needHandler()
        PlayEffect(audioCfg.mouseClick)
        if bestMixerVoApi:checkIsLockStatus()==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8469"),30)
            do return end
        end
        if closeCallBack then
            closeCallBack(selectText)
        end
        self:close()
    end
    local needItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall_Down.png", needHandler, 2, getlocal("bestMixer_i_need"), 26)
    needItem:setAnchorPoint(ccp(0.5, 0.5))
    needItem:setPosition(self.dialogWidth/2, 50)
    needItem:setScale(0.8)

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

function bestMixerSelectTextSD:dispose()

    self.dialogWidth = nil
    self.dialogHeight = nil

    self = nil
end
