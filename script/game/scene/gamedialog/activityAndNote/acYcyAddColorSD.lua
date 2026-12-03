
-- 云春游 上色进度小面板
acYcyAddColorSD=smallDialog:new()
function acYcyAddColorSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 540
    nc.dialogHeight = G_getLS(780,800)
    return nc
end

function acYcyAddColorSD:init(layerNum,parent,closeCallBack,pictureIdx)

    self.layerNum=layerNum
    self.closeCallBack = closeCallBack
    self.pictureIdx = pictureIdx
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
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
        self:closeNew()
    end
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setPosition(self.dialogWidth-30,self.dialogHeight-23)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local acVo = acYcyVoApi:getAcVo()

    local addColorStr = getlocal("acYcy_addColor")
    if acVo and acVo.version and acVo.version > 1 then
        addColorStr = getlocal("acYcy_addColor_v"..acVo.version)
    end

    local titleLb=GetTTFLabel(addColorStr,G_t4)
    titleLb:setColor(G_ColorWhite)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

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

function acYcyAddColorSD:refreshContent()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-16,self.dialogHeight-232-G_getLS(150,170)))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-232))
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp =CCSprite:create("public/acYcy/acYcy_topBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5,0))
    jpgBgSp:setPosition(bgWidth/2,bgHeight)
    self.blackBg:addChild(jpgBgSp)

    local acVo = acYcyVoApi:getAcVo()
    local picCfg = acVo.acCfg.pictureList[self.pictureIdx]
    -- 图片
    local picStr = "acYcy_bPic"..self.pictureIdx..".jpg"
    local colorScheduleStr = getlocal("acYcy_colorSchedule")
    if acVo and acVo.version and acVo.version > 1 then
        picStr = "acYcy_v"..acVo.version.."_bPic"..self.pictureIdx..".jpg"
        colorScheduleStr = getlocal("acYcy_colorSchedule_v"..acVo.version)
    end
    local iconSp
	if acVo.version > 2 then
        iconSp=LuaCCSprite:createWithFileName("public/acYcy/"..picStr,function()end)
    else
        iconSp=CCSprite:createWithSpriteFrameName(picStr)
	end
    iconSp:setAnchorPoint(ccp(0,0))
    iconSp:setPosition(15,bgHeight+13)
    self.blackBg:addChild(iconSp)

    local topDescLb = GetTTFLabelWrap(colorScheduleStr,G_getLS(22,18),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    topDescLb:setAnchorPoint(ccp(0,1))
    topDescLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+15,iconSp:getPositionY()+iconSp:getContentSize().height+10)
    self.blackBg:addChild(topDescLb)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local acCfg = acYcyVoApi:getCfg()
        local titleStr = getlocal("acYcy_addColorReward")
        local descStr = getlocal("acYcy_colorPrompt5")
        if acVo and acVo.version and acVo.version > 1 then
            titleStr = getlocal("acYcy_addColorReward_v"..acVo.version)
            descStr = getlocal("acYcy_colorPrompt5_v"..acVo.version)
        end
        G_showReward5(self.layerNum+1, CCSizeMake(530, 500), descStr, acCfg.p1[1].reward, titleStr, 4, {showProNum=true})
    end
    local infoItem = GetButtonItem6("adj_icon_record.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    infoItem:setPosition(self.blackBg:getContentSize().width-50,topDescLb:getPositionY()-topDescLb:getContentSize().height/2)
    infoItem:setScale(0.8)

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.blackBg:addChild(btnMenu)

    local acCfg = acYcyVoApi:getCfg()
    local sliderPosY = bgHeight - 45
    local minNum = 0
    local maxNum = math.min(acCfg.inputLimit,math.floor(acYcyVoApi:getColorPropNum()/acCfg.exchangeNeed))
    local selectNumTb = {}
    local sliderTb = {}

    local function computeNum()
        local colorNum,needPropNum = 0,0 -- 颜色种类数，需要颜料数
        for k,v in pairs(selectNumTb) do
            if v>0 then
                colorNum = colorNum + 1
                needPropNum = needPropNum + v*acCfg.exchangeNeed
            end
        end
        return colorNum,needPropNum
    end

    -- 需要消耗的颜料
    local needCostLb = GetTTFLabel("",G_getLS(20,16))
    local function refreshCostLb()
        if needCostLb then
            local num1,num2 = computeNum()
            needCostLb:setString(getlocal("acYcy_colorUse",{num2}))
        end
    end
    local acVo = acYcyVoApi:getAcVo()
    -- 图片
    local timerPosX = 415
    local proStr = "acYcy_colorBar"
    if acVo and acVo.version and acVo.version == 5 then
        proStr = "acYcy_v5_colorBar"
    elseif acVo and acVo.version and acVo.version >= 7 then
        proStr = "acYcy_v"..acVo.version.."_colorBar"
    end

    for k,v in pairs(acCfg.colors) do 

        local scheduleTimerPosY = topDescLb:getPositionY()-topDescLb:getContentSize().height-k*25
        -- 上色进度
        local scheduleTimer = AddProgramTimer(self.blackBg,ccp(topDescLb:getPositionX()+102,scheduleTimerPosY),110,120,nil,"acYcy_colorBarBg.jpg",proStr ..k..".png",130)
        local per = math.min(acYcyVoApi:getTravelOneColorPercent(self.pictureIdx,k), 1)*100
        scheduleTimer:setPercentage(per)
        local percentLb = GetTTFLabelWrap(getlocal("ac_ghost_lb3", {per}),20,CCSizeMake(self.dialogWidth-5-timerPosX,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        percentLb:setAnchorPoint(ccp(0,0.5))
        percentLb:setPosition(timerPosX,scheduleTimerPosY)
        self.blackBg:addChild(percentLb)

        local sliderBgSp = CCSprite:createWithSpriteFrameName("acYcy_sliderBg.jpg")
        sliderBgSp:setPosition(bgWidth/2+10,sliderPosY-(k-1)*68)
        sliderBgSp:setOpacity(0)
        self.blackBg:addChild(sliderBgSp)

        -- 选择上色数量
        local selectNumLb = GetTTFLabel("",24)
        selectNumLb:setAnchorPoint(ccp(0,0.5))
        sliderBgSp:addChild(selectNumLb)

        -- 滑动条
        local function sliderTouch(handler,object)
            local count = math.floor(object:getValue())
            selectNumTb[k] = count
            selectNumLb:setString(count)
            refreshCostLb()
        end

        local spBg =CCSprite:createWithSpriteFrameName("acYcy_sliderBarBg.jpg")
        local spPr =CCSprite:createWithSpriteFrameName("acYcy_sliderBar.jpg")
        local spPr1 =CCSprite:createWithSpriteFrameName("acYcy_sliderBarBtn.png")
        local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
        slider:setTouchPriority(-(self.layerNum-1)*20-6)
        slider:setIsSallow(true)
        slider:setMinimumValue(minNum)    
        slider:setMaximumValue(maxNum)
        slider:setValue(0)
        slider:setPosition(getCenterPoint(sliderBgSp))
        sliderBgSp:addChild(slider)
        sliderTb[k] = slider

        local function maxHandler()
            PlayEffect(audioCfg.mouseClick)
            if slider:getValue()<maxNum then
                slider:setValue(slider:getValue()+1)
                selectNumLb:setString(selectNumTb[k])
                refreshCostLb()
            end
        end
        local maxItem=GetButtonItem6("ac_common_plus.png",maxHandler)
        maxItem:setAnchorPoint(ccp(1,0.5))
        maxItem:setPosition(sliderBgSp:getContentSize().width+15,sliderBgSp:getContentSize().height/2)
        maxItem:setScale(0.8)
        selectNumLb:setPosition(maxItem:getPositionX()+25,slider:getPositionY())

        local function minHandler()
            PlayEffect(audioCfg.mouseClick)
            if slider:getValue()>minNum then
                slider:setValue(slider:getValue()-1)
                selectNumLb:setString(selectNumTb[k])
                refreshCostLb()
            end
        end
        local minItem=GetButtonItem6("acYcy_minBtn.png",minHandler)
        minItem:setAnchorPoint(ccp(0,0.5))
        minItem:setPosition(-12,maxItem:getPositionY())

        local sliderMenu = CCMenu:createWithItem(maxItem)
        sliderMenu:addChild(minItem)
        sliderMenu:setPosition(0,0)
        sliderMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        sliderBgSp:addChild(sliderMenu)

        -- 颜色图标
        local xOffset = 25
        local scaleValue = 1
        local colorIconStr = "acYcy_color"..k..".png"
        local recommondFlagStr = ""
        if acVo and acVo.version and acVo.version > 1 then
            colorIconStr = "acYcy_v"..acVo.version.."_color"..k..".png"
            -- 是推荐颜色的话换成推荐颜色图标
            if v == picCfg.needColor[1] or v == picCfg.needColor[2] then
                recommondFlagStr = "recommondFlagIcon.png"
            end
            xOffset = 0
            scaleValue = 0.8
            if acVo and acVo.version then
                if acVo.version == 3 or acVo.version == 4 or acVo.version == 5 then
                    scaleValue = 0.6
                    xOffset = 10
                elseif acVo.version == 7 then
                    scaleValue = 0.7
                    xOffset = 23
                end
            end
        end
        
        local colorSp = CCSprite:createWithSpriteFrameName(colorIconStr)
        colorSp:setAnchorPoint(ccp(1,0.5))
        colorSp:setPosition(minItem:getPositionX()-xOffset,slider:getPositionY())
        colorSp:setScale(scaleValue)
        sliderBgSp:addChild(colorSp)
        if recommondFlagStr ~= "" then
            local recommondFlagSp = CCSprite:createWithSpriteFrameName(recommondFlagStr)
            recommondFlagSp:setAnchorPoint(ccp(1, 1))
            recommondFlagSp:setPosition(minItem:getPositionX()-xOffset-5,slider:getPositionY() + 30)
            sliderBgSp:addChild(recommondFlagSp)

            if acVo and acVo.version then
                if acVo.version == 4 then
                    recommondFlagSp:setPositionX(colorSp:getPositionX()+10)
                elseif acVo.version == 7 then
                    recommondFlagSp:setPositionX(colorSp:getPositionX())
                end
            end
        end
    end

    local prop = FormatItem(acCfg.acPropC)[1]
    local colorPropNumLb = GetTTFLabelWrap(prop.name..":"..acYcyVoApi:getColorPropNum(),G_getLS(20,16),CCSizeMake((bgWidth-100)/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    colorPropNumLb:setAnchorPoint(ccp(0,0))
    colorPropNumLb:setPosition(20,10)
    -- colorPropNumLb:setColor(G_subTitleColor)
    self.blackBg:addChild(colorPropNumLb)

    needCostLb:setAnchorPoint(ccp(1,0))
    needCostLb:setPosition(bgWidth-20,10)
    -- needCostLb:setColor(G_subTitleColor)
    self.blackBg:addChild(needCostLb)

    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if acYcyVoApi:checkHasAlliance()==false then
            do return end
        end
        local colorNum,needPropNum = computeNum()

        local colorPrompt1Str = getlocal("acYcy_colorPrompt1")
        local colorPrompt3Str = getlocal("acYcy_colorPrompt3")
        local colorPrompt2Str = getlocal("acYcy_colorPrompt2",{needPropNum,colorNum})
        local colorPrompt4Str = getlocal("acYcy_colorPrompt4",{acCfg.memberLimit})
        local hasWrongColor = false
        if acVo and acVo.version and acVo.version > 1 then
            colorPrompt1Str = getlocal("acYcy_colorPrompt1_v"..acVo.version)
            colorPrompt3Str = getlocal("acYcy_colorPrompt3_v"..acVo.version)
            colorPrompt2Str = getlocal("acYcy_colorPrompt2_v"..acVo.version,{needPropNum,colorNum})
            colorPrompt4Str = getlocal("acYcy_colorPrompt4_v"..acVo.version,{acCfg.memberLimit})

            local needColor = picCfg.needColor
            for i = 1, #selectNumTb do
                if i ~= needColor[1] and i ~= needColor[2] and selectNumTb[i] > 0 then
                    hasWrongColor = true
                    break;
                end
            end
        end

        if colorNum<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),colorPrompt1Str,28)
            do return end
        end
        if acYcyVoApi:getColorPropNum()<needPropNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),colorPrompt3Str,28)
            do return end
        end
        local function confirm()
            local function requestCallBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    local retData = sData.data.ycy
                    if retData then
                        self.upgradeFlag = true
                        acYcyVoApi:updateData(retData)
                        if retData.reward then
                            local tb1 = {}
                            tb1.name = getlocal("confirm")
                            local titleStr = getlocal("activity_wheelFortune4_reward")
                            local descStr = getlocal("acYcy_addColorDesc2",{needPropNum})
                            if acVo and acVo.version and acVo.version > 1 then
                                descStr = getlocal("acYcy_addColorDesc2_v"..acVo.version,{needPropNum})
                            end
                            local rewardTb = FormatItem(retData.reward)
                            -- for k,v in pairs(rewardTb) do
                            --     G_addPlayerAward(v.type,v.key,v.id,v.num)
                            -- end
                            G_showRewardSmallDialog(self.layerNum+1,rewardTb,{tb1},titleStr,descStr)
                        end
                        self:refreshContent()
                    end
                end
            end
            socketHelper:ycy_addColor(requestCallBack,self.pictureIdx,selectNumTb)
        end
        local function confirm2()
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),colorPrompt2Str,nil,self.layerNum+1)
        end
        if acYcyVoApi:checkAddColorValid()==false then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm2,getlocal("dialog_title_prompt"),colorPrompt4Str,nil,self.layerNum+1)
        elseif hasWrongColor then   --颜色不对的时候给个提示
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm2,getlocal("dialog_title_prompt"),getlocal("acYcy_colorPrompt6_v"..acVo.version),nil,self.layerNum+1)
        else
            confirm2()
        end
    end

    local addColorBtnStr = getlocal("acYcy_addColor")
    local addColorDescStr = getlocal("acYcy_addColorDesc")
    if acVo and acVo.version and acVo.version > 1 then
        addColorBtnStr = getlocal("acYcy_addColor_v"..acVo.version)
        addColorDescStr = getlocal("acYcy_addColorDesc_v"..acVo.version)
    end
    local sureItem=GetButtonItem6("newUI_btn4.png",sureHandler,addColorBtnStr,G_getLS(20,16))
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    sureItem:setPosition(bgWidth/2,-35)
    -- sureItem:setScale(0.8)

    local btnMenu = CCMenu:createWithItem(sureItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.blackBg:addChild(btnMenu)

    local bottomDescLb = GetTTFLabelWrap(addColorDescStr,G_getLS(20,16),CCSizeMake(bgWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    bottomDescLb:setAnchorPoint(ccp(0.5,1))
    bottomDescLb:setPosition(bgWidth/2,sureItem:getPositionY()-sureItem:getContentSize().height*sureItem:getScale()/2-10)
    bottomDescLb:setColor(ccc3(227,139,105))
    self.blackBg:addChild(bottomDescLb)
end

function acYcyAddColorSD:closeNew()
    if self.closeCallBack and self.upgradeFlag==true then
        self.closeCallBack()
    end
    self:close()
end

function acYcyAddColorSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removeTexture("public/acYcy/acYcy_topBg.jpg")
end




