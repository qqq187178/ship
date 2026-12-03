-- 每日提示面板，可以勾选当日不再提示按钮（新版）
dailyPromptSDNew=newSmallDialog:new()

function dailyPromptSDNew:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function dailyPromptSDNew:initContent()
    self:initTipInfo(self.layerNum, self.dataTb.params, self.dataTb.closeCallBack)
end

function dailyPromptSDNew:dispose()
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end

function dailyPromptSDNew:closeNew()
    self:saveStringHandler()
    self:close()
end

function dailyPromptSDNew:saveStringHandler()
    if self.selectFlag==true then
        local zoneId=base.curZoneID
        local uid=playerVoApi:getUid()
        local key=zoneId.."@"..uid.."@dailyPrompt".."@"..self.dataTb.params.name
        local valueStr=base.serverTime
        CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
        CCUserDefault:sharedUserDefault():flush()
    end
end

function dailyPromptSDNew:initTipInfo(layerNum,params,closeCallBack)
    local dialogWidth,dialogHeight = self.dialogWidth, self.dialogHeight

    -- 是否勾选
    self.selectFlag = false
    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local btnY = 50
    -- 确定按钮
    local function confirmHandler()
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
        if closeCallBack then
            closeCallBack()
        end
    end

    local confirmBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(dialogWidth/2 - 120, btnY), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmHandler, {childNum=1, anchorCcp=ccp(0.5, 0.5)})

    -- 取消按钮
    local function cancelHandler()
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    local cancelBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(dialogWidth/2 + 120, btnY), getlocal("cancel"), "newUI_btn4.png", "newUI_btn4.png", cancelHandler, {childNum=1, anchorCcp=ccp(0.5, 0.5)})

    local checkSp = CCSprite:createWithSpriteFrameName("newUI_select1.png")
    local function checkHandler()
        PlayEffect(audioCfg.mouseClick)
        if self.selectFlag==true then
            self.selectFlag = false
        else
            self.selectFlag = true
        end
        if checkSp then
            checkSp:setVisible(self.selectFlag)
        end
    end
    
    -- 今日不再提示文本
    local promptLbY = 110
    local noPromptLb = G_addWrapLb(self.bgLayer, ccp(210, promptLbY), getlocal("alienWeapon_not_prompt_day"), G_getLS(20,18), dialogWidth/2, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=1})

    -- 选择框
    local checkItem, checkMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(noPromptLb:getPositionX() - 45, promptLbY), "", "newUI_select2.png", "newUI_select2.png", checkHandler, {childNum=1, anchorCcp=ccp(0.5, 0.5)})

    checkSp:setAnchorPoint(ccp(0.5,0.5))
    checkSp:setVisible(self.selectFlag)
    checkSp:setPosition(checkMenu:getPositionX(),checkMenu:getPositionY())
    self.bgLayer:addChild(checkSp,2)

    -- 提示文本背景
    local blackBg=G_addScale9Sp(self.bgLayer, ccp(dialogWidth/2, dialogHeight-65), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(dialogWidth-10,dialogHeight-65 - (promptLbY + 30)), {anchorCcp=ccp(0.5, 1), chilNum=1} )

    local contentLbTv = G_LabelTableView(CCSizeMake(blackBg:getContentSize().width - 60,blackBg:getContentSize().height - 40),params.content or "",G_getLS(20, 18),kCCTextAlignmentCenter,nil)
    contentLbTv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    contentLbTv:setMaxDisToBottomOrTop(50)
    contentLbTv:setPosition(ccp(30,20))
    blackBg:addChild(contentLbTv)

end