-- 军团宴会 设置开启时间的通知弹板
acAllianceDinnerOpenTimeSetSD=newSmallDialog:new()

function acAllianceDinnerOpenTimeSetSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("boatImage/newUI2/newUI_tankFactory")
	return nc
end

function acAllianceDinnerOpenTimeSetSD:removePlistOrJpg()
    G_rp("boatImage/newUI2/newUI_tankFactory")
end

function acAllianceDinnerOpenTimeSetSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self:initMainInfo()
end

function acAllianceDinnerOpenTimeSetSD:initMainInfo()
    local acVo = acAllianceDinnerVoApi:getAcVo()
    local setTimes = acVo and acVo.setTimes or 0
    local setLimit = acAllianceDinnerVoApi:getAcCfg("setTimeLimit")
    local selfAlliance = allianceVoApi:getSelfAlliance()
    local preTime = acVo.presetTime -- 预设的时间
    local aRole
    if selfAlliance ~= nil then
        aRole = tonumber(selfAlliance.role)
    end

    -- 一行描述
    local descLb = G_addLb(self.bgLayer, ccp(self.bgSize.width/2, self.bgSize.height - 80), getlocal("activity_ADinner_lb_timeFormatTips"), G_getLS(20,18), {anchorCcp=ccp(0.5, 1), childNum=1, fColor=G_subTitleColor})

    -- 预设的时间
    local numBgY = 150
    -- 小时
    local timeValue1 = preTime and preTime[1] or 0
    local maxNum1 = 23
    
    local function resetLeftValue(valueNum)
        if valueNum and valueNum >= 0 and valueNum <= 23 then
            timeValue1 = valueNum
            if valueNum == 0 then
                self.lbNumLeft:setString("00")
            else
                self.lbNumLeft:setString(valueNum)
            end

        end
    end

    local function touchNumBg(object,name,tag)
        local numLen = string.len(maxNum1)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetLeftValue,getlocal("yh_inputNum_title"),getlocal("activity_ADinner_lb_inputNum"))
    end

    local numBgLeft = LuaCCSprite:createWithSpriteFrameName("newUI_lbBkg.png",touchNumBg)
    numBgLeft:setAnchorPoint(ccp(0.5, 0.5))
    numBgLeft:setTouchPriority(-(self.layerNum-1)*20-8)
    numBgLeft:setPosition(210, numBgY)
    self.bgLayer:addChild(numBgLeft)

    local lbStrLeft = timeValue1 == 0 and "00" or timeValue1
    self.lbNumLeft=GetTTFLabel(lbStrLeft, 18)
    self.lbNumLeft:setPosition(getCenterPoint(numBgLeft))
    self.lbNumLeft:setAnchorPoint(ccp(0.5,0.5));
    numBgLeft:addChild(self.lbNumLeft,2)

    -- 分钟
    local timeValue2 = preTime and preTime[2] or 0
    local maxNum2 = 59
    
    local function resetRightValue(valueNum)
        if valueNum and valueNum >= 0 and valueNum <= 59 then
            timeValue2 = valueNum
            if valueNum == 0 then
                self.lbNumRight:setString("00")
            else
                self.lbNumRight:setString(valueNum)
            end
        end
    end

    local function touchNumBgRight(object,name,tag)
        local numLen = string.len(maxNum2)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetRightValue,getlocal("yh_inputNum_title"),getlocal("activity_ADinner_lb_inputNum"))
    end

    local numBgRight = LuaCCSprite:createWithSpriteFrameName("newUI_lbBkg.png",touchNumBgRight)
    numBgRight:setAnchorPoint(ccp(0.5, 0.5))
    numBgRight:setTouchPriority(-(self.layerNum-1)*20-8)
    numBgRight:setPosition(self.bgSize.width - 210, numBgY)
    self.bgLayer:addChild(numBgRight)

    local lbStrRight = timeValue2 == 0 and "00" or timeValue2
    self.lbNumRight=GetTTFLabel(lbStrRight,18)
    self.lbNumRight:setPosition(getCenterPoint(numBgRight))
    self.lbNumRight:setAnchorPoint(ccp(0.5,0.5));
    numBgRight:addChild(self.lbNumRight,2)
    
    -- 设置按钮
    local btnY = 20
    local function setTimeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 没军团
        if selfAlliance == nil then -- 没军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
            do return end
        end

        -- 宴会已经开了
        local dinnerOpen = acAllianceDinnerVoApi:checkDinnerOpen()
        if dinnerOpen == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_canNotSetTime"),28)
            do return end
        end

        -- 宴会结束了
        if dinnerOpen == false then
            local acVo = acAllianceDinnerVoApi:getAcVo()
            local openFlag = acVo.startFlag
            if openFlag == 1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_lb_dinnerEnd"),28)
                do return end
            end
        end

        local function reqCallBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_setTimeSuccess"),28)
            self:close()
        end

        acAllianceDinnerVoApi:setDinnerOpenTime(timeValue1, timeValue2, reqCallBack)
    end
    local btnSetTime = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2, btnY), getlocal("alliance_scene_setting_title"), "newUI_btn5.png", "newUI_btn5.png", setTimeFunc, {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=5})
    self.btnSetTime = btnSetTime
    btnSetTime:setEnabled(false)
    if aRole and (aRole == 1 or aRole == 2) and (setTimes < setLimit) then
        btnSetTime:setEnabled(true)
    end

    -- 冒号
    local splitLb = G_addLb(self.bgLayer, ccp(self.bgSize.width/2, numBgY), ":", 34, {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=ccc3(126, 144, 169)})

    -- 剩余设置时间的次数
    local leftTimeLb = G_addWrapLb(self.bgLayer, ccp(self.bgSize.width/2, btnY + G_getH(btnSetTime) + 10), getlocal("activity_ADinner_lb_leftTimeSet",{setLimit-setTimes, setLimit}), G_getLS(20,18), self.bgSize.width - 20 , {anchorCcp=ccp(0.5, 0), lbType="center", fColor=G_subTitleColor})
    self.leftTimeLb = leftTimeLb
end

function acAllianceDinnerOpenTimeSetSD:refreshUI()
    local acVo = acAllianceDinnerVoApi:getAcVo()
    local setTimes = acVo and acVo.setTimes or 0
    local setLimit = acAllianceDinnerVoApi:getAcCfg("setTimeLimit")

    if setTimes >= setLimit and self.btnSetTime then
        self.btnSetTime:setEnabled(false)
    end

    if self.leftTimeLb and tolua.cast(self.leftTimeLb, "CCLabelTTF") then
        local lbStr = getlocal("activity_ADinner_lb_leftTimeSet",{setLimit-setTimes, setLimit})
        self.leftTimeLb:setString(lbStr)
    end
end