-- 战争指挥部 技能修理
warDirectorSkillRepairSD=smallDialog:new()
function warDirectorSkillRepairSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 550
    nc.dialogHeight = 550

    return nc
end

function warDirectorSkillRepairSD:init(layerNum,parent,closeCallBack,skillKey)

    self.layerNum=layerNum
    self.closeCallBack = closeCallBack
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    self.skillKey = skillKey
    self.operateFlag = false -- 是否需要刷新数据

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    self.closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    self.closeBtnItem:setPosition(0,0)
    self.closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(self.closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-self.closeBtnItem:getContentSize().width,self.dialogHeight-self.closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    self.titleLb=GetTTFLabel(getlocal("fight_scene_repaire"),titleFontSize)
    self.titleLb:setColor(titleFontColor)
    self.titleLb:setAnchorPoint(ccp(0.5,0.5))
    self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-25))
    dialogBg:addChild(self.titleLb)

    self:refreshContent()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function warDirectorSkillRepairSD:refreshContent()

    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5,5,1,1),function()end)
    self.contentBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    self.contentBg:setPosition(getCenterPoint(self.bgLayer))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)

    local skillData = warDirectorVoApi:getSkillData(self.skillKey)
    local skillIconSp = nil
    if skillData==nil then
        skillIconSp = GraySprite:createWithSpriteFrameName(warDirectorVoApi:getSkillPicName(self.skillKey))
    else
        skillIconSp = CCSprite:createWithSpriteFrameName(warDirectorVoApi:getSkillPicName(self.skillKey))
    end
    skillIconSp:setAnchorPoint(ccp(0.5,1))
    skillIconSp:setPosition(75,self.dialogHeight-75)
    self.contentBg:addChild(skillIconSp)

    local skillNameLb = GetTTFLabelWrap(warDirectorVoApi:getSkillName(self.skillKey),G_t4,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    skillNameLb:setAnchorPoint(ccp(0,1))
    skillNameLb:setPosition(skillIconSp:getPositionX()+skillIconSp:getContentSize().width/2+35,skillIconSp:getPositionY())
    self.contentBg:addChild(skillNameLb)

    local skillLv = warDirectorVoApi:getSkillLevel(self.skillKey)
    local skillLvLb = GetTTFLabel(getlocal("world_war_level",{G_LV()..skillLv}),G_getLS(22,18))
    skillLvLb:setAnchorPoint(ccp(0,1))
    skillLvLb:setPosition(skillNameLb:getPositionX(),skillNameLb:getPositionY()-skillNameLb:getContentSize().height-10)
    self.contentBg:addChild(skillLvLb)

    local nowDurable = warDirectorVoApi:getSkillDurableValue(self.skillKey)
    local maxDurable = warDirectorVoApi:getSkillMaxDurableValue()
    local durableLb = GetTTFLabelWrap(getlocal("warDirect_skillDurable",{nowDurable.."/"..maxDurable}),G_getLS(20,16),CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    durableLb:setAnchorPoint(ccp(0,1))
    durableLb:setPosition(skillNameLb:getPositionX(),skillLvLb:getPositionY()-skillLvLb:getContentSize().height-10)
    self.contentBg:addChild(durableLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,durableLb:getPositionY()-durableLb:getContentSize().height-20-90))
    blackBg:setPosition(self.dialogWidth/2,durableLb:getPositionY()-durableLb:getContentSize().height-20)
    self.contentBg:addChild(blackBg)

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height

    local durableDescLb = GetTTFLabelWrap(getlocal("warDirect_addDurable"),G_getLS(22,18),CCSizeMake(bgWidth-50,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
    durableDescLb:setAnchorPoint(ccp(1,1))
    durableDescLb:setPosition(bgWidth/2,bgHeight-30)
    blackBg:addChild(durableDescLb)

    local numBgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png")
    numBgSp:setAnchorPoint(ccp(0,0.5))
    numBgSp:setPosition(durableDescLb:getPositionX(),durableDescLb:getPositionY()-durableDescLb:getContentSize().height/2)
    blackBg:addChild(numBgSp,1)

    local maxNum = math.ceil((maxDurable - nowDurable)/warDirectorCfg.main.fixEND)
    local selectNum = maxNum
    local function getRepairValue(num)
        return num*warDirectorCfg.main.fixEND
    end
    local selectNumLb = GetTTFLabel(getRepairValue(maxNum),23)
    selectNumLb:setAnchorPoint(ccp(0.5,0.5))
    selectNumLb:setPosition(getCenterPoint(numBgSp))
    numBgSp:addChild(selectNumLb)

    local propNumLb = nil
    local function showCostHandler()
        if propNumLb~=nil then
            local hasNum = warDirectorVoApi:getPropNumFromBag(warDirectorCfg.main.fixItem)
            propNumLb:setString(FormatNumber(selectNum).."/"..FormatNumber(hasNum))
            if hasNum>=selectNum then
                propNumLb:setColor(G_ColorEquipGreen)
            else
                propNumLb:setColor(G_ColorRedFlower)
            end
        end
    end

    -- 滑动条
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        selectNum = count
        selectNumLb:setString(getRepairValue(count))
        showCostHandler()
    end

    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-3)
    slider:setIsSallow(true)
    slider:setMinimumValue(1)    
    slider:setMaximumValue(maxNum)
    slider:setValue(selectNum)
    slider:setPosition(bgWidth/2,durableDescLb:getPositionY()-durableDescLb:getContentSize().height-60)
    slider:setScale(0.8)
    blackBg:addChild(slider,6)

    local propIcon = CCSprite:createWithSpriteFrameName("warDirect_propIcon_r1.png")
    propIcon:setAnchorPoint(ccp(1,1))
    propIcon:setPosition(bgWidth/2,slider:getPositionY()-50)
    propIcon:setScale(60/propIcon:getContentSize().height)
    blackBg:addChild(propIcon)

    local hasNum = warDirectorVoApi:getPropNumFromBag(warDirectorCfg.main.fixItem)     
    propNumLb = GetTTFLabel(FormatNumber(selectNum).."/"..FormatNumber(hasNum),23)
    propNumLb:setAnchorPoint(ccp(0,0.5))
    propNumLb:setPosition(propIcon:getPositionX()+5,propIcon:getPositionY()-30)
    blackBg:addChild(propNumLb)
    if hasNum>=selectNum then
        propNumLb:setColor(G_ColorEquipGreen)
    else
        propNumLb:setColor(G_ColorRedFlower)
    end

    local function maxHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()<maxNum then
            slider:setValue(slider:getValue()+1)
            selectNumLb:setString(getRepairValue(selectNum))
            showCostHandler()
        end
    end
    local maxItem=GetButtonItem("newUI_moreBtn.png","newUI_moreBtn_Down.png","newUI_moreBtn_Down.png",maxHandler)
    maxItem:setAnchorPoint(ccp(0,0.5))
    maxItem:setPosition(bgWidth/2+160,slider:getPositionY())

    local function minHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()>1 then
            slider:setValue(slider:getValue()-1)
            selectNumLb:setString(getRepairValue(selectNum))
            showCostHandler()
        end
    end
    local minItem=GetButtonItem("newUI_lessBtn.png","newUI_lessBtn_Down.png","newUI_lessBtn_Down.png",minHandler)
    minItem:setAnchorPoint(ccp(1,0.5))
    minItem:setPosition(bgWidth/2-160,slider:getPositionY())

    local function operateHandler()
        PlayEffect(audioCfg.mouseClick)
        local function callBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.operateFlag = true
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),30)
                if self.closeCallBack and self.operateFlag==true then
                    self.closeCallBack()
                end
                self:close()
            end
        end
        local costPropNum,costGemsNum = warDirectorVoApi:getRepairNeed(self.skillKey,getRepairValue(selectNum))
        local function confirm()
            socketHelper:warDirectorSkillRepair(callBack,self.skillKey,getRepairValue(selectNum),costPropNum,costGemsNum)
        end
        if costGemsNum>0 then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("warDirect_durableNeedGemsPrompt",{costGemsNum}),nil,self.layerNum+1)
        else
            confirm()
        end
    end

    local operateItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,nil,getlocal("fight_scene_repaire"),26)
    operateItem:setAnchorPoint(ccp(0.5,0.5))
    operateItem:setScale(0.8)
    operateItem:setPosition(bgWidth/2,-45)

    local btnMenu=CCMenu:createWithItem(operateItem)
    btnMenu:addChild(minItem)
    btnMenu:addChild(maxItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    blackBg:addChild(btnMenu,1)
end

function warDirectorSkillRepairSD:tick()
end

function warDirectorSkillRepairSD:dispose()

    self.contentBg = nil
    self.closeBtnItem = nil
    self.closeBtn = nil
    self.titleLb = nil
    self = nil
end




