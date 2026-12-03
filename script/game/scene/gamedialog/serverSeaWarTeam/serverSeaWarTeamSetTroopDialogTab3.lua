-- 海域战争 设置防守后备部队
serverSeaWarTeamSetTroopDialogTab3={}
function serverSeaWarTeamSetTroopDialogTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.type = G_FIGHT_TYPE_ServerSea3

    G_ap("public/armyGather/armyGatherImage")
    return nc
end

function serverSeaWarTeamSetTroopDialogTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initPartnerContent()

    return self.bgLayer
end

-- 队员加入界面
function serverSeaWarTeamSetTroopDialogTab3:initPartnerContent()

    if self.contentBg ~= nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil

        self.sliderTb = nil
        self.fleetSelectTb = nil
    end

    local cellHeight = G_is5x(120,105)

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth,cellHeight*6+35))
    self.contentBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight-160)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    serverSeaWarTeamVoApi:addTroopInfoBtn(self.contentBg,self.layerNum,ccp(20, bgHeight))
    
    local limitNumLb = G_addWrapLb(self.contentBg, ccp(75, bgHeight-25), getlocal("serverSeaWarTeam_setTroop3_num",{serverSeaWarTeamVoApi:getCfg("addLimit")}), G_getLS(20, 18), 400, {anchorCcp = ccp(0,0.5), fColor = G_ColorWhite, lbType = "left", lbTypeV = "center"})

    local function showTroopLog()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        serverSeaWarTeamVoApi:showFleetPoolSD(self.layerNum+1,G_FIGHT_TYPE_ServerSea3)
    end

    G_addBtn(self.contentBg, self.layerNum, ccp(bgWidth-20,limitNumLb:getPositionY()), nil, "seaWar_troopLog.png", "seaWar_troopLog.png", showTroopLog, {anchorCcp=ccp(1,0.5), childNum=9})

    self.canUseFleetTb = serverSeaWarTeamVoApi:getTroop3CanUseFleets()
    self.selectNumTb = {0,0,0,0,0,0}
    self.selectMaxNumTb = {0,0,0,0,0,0}
    self.selectNumLb = {}
    self.editXBoxTb = {}
    local yOffSet = 5
    local startPosY = bgHeight - 60 - yOffSet
    self.targetTroops = tankVoApi:getTankTroopsByType(G_FIGHT_TYPE_ServerSea3)

    for k,v in pairs(self.targetTroops) do
        if v and v[1] and v[2] then
            self.selectNumTb[k] = v[2] -- 上一次设置的数量，初始化
            self:addFleetSelectNum(k, v[2])
        end
    end

    local iconHeight = G_is5x(80,65)
    for idx = 1, 6, 1 do

        local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(14, 14, 2, 2), function()end)
        cellBg:setAnchorPoint(ccp(0.5,1))
        cellBg:setContentSize(CCSize(bgWidth-6,cellHeight))
        cellBg:setPosition(bgWidth / 2, startPosY)
        self.contentBg:addChild(cellBg)

        startPosY = startPosY - cellHeight - yOffSet

        local v = self.targetTroops[idx]
        if v and v[1] then
            local fleetSp = tankVoApi:getFleetPicSp(v[1],function()end,4)
            fleetSp:setAnchorPoint(ccp(0, 0.5))
            fleetSp:setPosition(15, cellHeight/2)
            fleetSp:setScale(iconHeight / fleetSp:getContentSize().width)
            cellBg:addChild(fleetSp)

            local fleetNameLb = GetTTFLabelWrap(G_getFleetName(v[1]),G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            fleetNameLb:setAnchorPoint(ccp(0,0.5))
            fleetNameLb:setPosition(fleetSp:getPositionX() + fleetSp:getContentSize().width*fleetSp:getScale()+15, fleetSp:getPositionY() + fleetSp:getContentSize().height*fleetSp:getScale()/2-fleetNameLb:getContentSize().height/2)
            cellBg:addChild(fleetNameLb)

            local maxNum = self:getMaxNum(idx)
            self.selectMaxNumTb[idx] = maxNum

            local barPosY = fleetSp:getPositionY() - fleetSp:getContentSize().height*fleetSp:getScale()/2+15
            if serverSeaWarTeamVoApi:checkIsPrepare() == true then
                self:initSlider(cellBg,idx,fleetSp:getPositionX() + fleetSp:getContentSize().width*fleetSp:getScale()+15,barPosY)
            end

            local editXBox

            local function clickNumBg()
                if serverSeaWarTeamVoApi:checkIsPrepare() == false then
                    do return end
                end
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if G_isNull(editXBox) == false then
                    editXBox:setVisible(true)
                end
            end
            local numBg = LuaCCScale9Sprite:createWithSpriteFrameName("armyGather_lbBg.png",CCRect(49,17,2,2),clickNumBg)
            numBg:setContentSize(CCSizeMake(120,40.8))
            numBg:setAnchorPoint(ccp(1,1))
            numBg:setPosition(cellBg:getContentSize().width-15, fleetNameLb:getPositionY()+G_is5x(15,10))
            if serverSeaWarTeamVoApi:checkIsPrepare() == false then
                numBg:setAnchorPoint(ccp(1,0.5))
                numBg:setPositionY(G_getH(cellBg)/2)
                
                fleetNameLb:setPositionY(G_getH(cellBg)/2)
            end
            numBg:setTouchPriority((-(self.layerNum-1)*20-4))
            cellBg:addChild(numBg)

            local fleetNumLb = GetTTFLabelWrap(self:getCurNum(idx),20,CCSizeMake(numBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            fleetNumLb:setAnchorPoint(ccp(0.5,0.5))
            fleetNumLb:setPosition(getCenterPoint(numBg))
            numBg:addChild(fleetNumLb)
            self.selectNumLb[idx] = fleetNumLb

            local function clickEditBox(fn,eB,str,type)
                if serverSeaWarTeamVoApi:checkIsPrepare() == false then
                    do return end
                end
                local num = tonumber(eB:getText())
                if type==1 then  --检测文本内容变化
                    local num1 = tonumber(str)
                    if num1 then
                        if num1<1 then
                            num1 = 0
                        end
                    else
                        num1 = 0
                    end
                    eB:setText(num1)
                elseif type==2 then
                    eB:setVisible(false)
                    if num then
                        if G_isNull(fleetNumLb) == false then
                            fleetNumLb:setString(num)
                        end
                        if G_isNull(self.sliderTb[idx]) == false then
                            self.sliderTb[idx]:setValue(num)
                        end
                    end
                end 
            end

            local numBgTmp = LuaCCScale9Sprite:createWithSpriteFrameName("armyGather_lbBg.png",CCRect(49,17,2,2),function()end)
            numBgTmp:setContentSize(numBg:getContentSize())
            editXBox=CCEditBox:createForLua(CCSize(numBgTmp:getContentSize().width,numBgTmp:getContentSize().height),numBgTmp,nil,nil,clickEditBox)
            editXBox:setPosition(ccp(G_getPx(numBg)-numBg:getContentSize().width/2,G_getPy(numBg)-numBg:getContentSize().height/2))
            if G_isIOS()==true then
                editXBox:setInputMode(CCEditBox.kEditBoxInputModePhoneNumber)
            else
                editXBox:setInputMode(CCEditBox.kEditBoxInputModeAny)
            end
            editXBox:setText(self:getCurNum(idx))
            editXBox:setVisible(false)
            cellBg:addChild(editXBox,3,55001)
            self.editXBoxTb[idx] = editXBox
        else
            self.selectNumTb[idx] = 0
            self.selectMaxNumTb[idx] = 0
            local nullLb = GetTTFLabelWrap(getlocal("alliance_info_content"),G_t4,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nullLb:setAnchorPoint(ccp(0.5,0.5))
            nullLb:setPosition(getCenterPoint(cellBg))
            cellBg:addChild(nullLb)
        end
    end

    if serverSeaWarTeamVoApi:checkCanSetTroops(true) then
        local function attackHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if serverSeaWarTeamVoApi:checkCanSetTroops() == false then
                do return end
            end
            self:joinHandler()
        end
        local attackItem=GetButtonItem6("newUI_btn1.png",attackHandler,getlocal("collect_border_save"),G_getLS(20,16))
        attackItem:setPosition(G_VisibleSizeWidth/2,G_is5x(-120,-95))

        local btnMenu=CCMenu:createWithItem(attackItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority((-(self.layerNum-1)*20-6))
        self.contentBg:addChild(btnMenu,3)
    end
end

function serverSeaWarTeamSetTroopDialogTab3:getCurNum(idx)
    return self.selectNumTb[idx]
end

function serverSeaWarTeamSetTroopDialogTab3:joinHandler()

    local fleetInfo = {{},{},{},{},{},{}}
    local tmpTroop = self:getSelectFleet()
    local allIsZero = true
    for k, v in pairs(tmpTroop) do
        if v[1] and v[2] then
            fleetInfo[k][1] = tonumber(RemoveFirstChar(v[1]))
            fleetInfo[k][2] = v[2]
            if v[2] > 0 then
                allIsZero = false
            end
        end
    end

    if allIsZero == true then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wxtm_lb17"),28)
        do return end
    end

    local function saveCallback()
        local function joinCallBack()

        end
        serverSeaWarTeamVoApi:requestSetTroop(joinCallBack,3,fleetInfo)
    end
    
    local costFleets = tankVoApi:checkFleetPoolEnough(G_FIGHT_TYPE_ServerSea3,fleetInfo,true)
    if costFleets and SizeOfTable(costFleets)>0 then
        smallDialog:showWorldWarCostTanksDialog("PanelHeaderPopup.png",CCSizeMake(550,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,saveCallback,costFleets,self.type)
    else
        saveCallback()
    end
end

function serverSeaWarTeamSetTroopDialogTab3:getTargetFleetKey(idx)
    return "a"..self.targetTroops[idx][1]
end

-- 获取上次设置的数量（初始化）
function serverSeaWarTeamSetTroopDialogTab3:getTargetFleetNum(idx)
    return self.targetTroops[idx][2]
end

function serverSeaWarTeamSetTroopDialogTab3:getLeftNumByKey(idx)
    local fleetKey = self:getTargetFleetKey(idx)
    local fleetId = tonumber(RemoveFirstChar(fleetKey))
    local selectNum = 0
    if self.fleetSelectTb and self.fleetSelectTb[fleetKey] then
        selectNum = self.fleetSelectTb[fleetKey]
    end
    local hasNum = 0
    if self.canUseFleetTb and self.canUseFleetTb[fleetKey] then
        hasNum = self.canUseFleetTb[fleetKey]
    end
    hasNum = hasNum - selectNum
    if hasNum < 0 then
        hasNum = 0
    end
    return hasNum
end

function serverSeaWarTeamSetTroopDialogTab3:getMaxNum(idx)
    local troopNum = serverSeaWarTeamVoApi:getCfg("addLimit")
    local hasNum = self:getLeftNumByKey(idx)
    local bRet = math.min(troopNum, hasNum) + self:getTargetFleetNum(idx)
    bRet = math.min(troopNum, bRet)
    return bRet
end

function serverSeaWarTeamSetTroopDialogTab3:refreshSliderMaxValue(idx,num)
    if self.sliderTb then
        for k, v in pairs(self.sliderTb) do
            if k ~= idx and self:getTargetFleetKey(k) == self:getTargetFleetKey(idx) then
                local maxNum = self:getMaxNum(k)
                if v:getValue() <= maxNum then
                    v:setMaximumValue(maxNum)
                    if self.selectNumLb[k] then
                        self.selectMaxNumTb[k] = maxNum
                        self.selectNumLb[k]:setString(math.floor(v:getValue()))
                    end
                end
            end
        end
    end
end

function serverSeaWarTeamSetTroopDialogTab3:addFleetSelectNum(idx, num)
    if self.fleetSelectTb == nil then
        self.fleetSelectTb = {}
    end
    local fleetKey = self:getTargetFleetKey(idx)
    if self.fleetSelectTb[fleetKey] then
        self.fleetSelectTb[fleetKey] = self.fleetSelectTb[fleetKey] + num
    else
        self.fleetSelectTb[fleetKey] = num
    end
end

function serverSeaWarTeamSetTroopDialogTab3:refreshFleetSelectNum(idx,num)
    if self.selectNumLb and self.selectNumLb[idx] then
        local tmp = self.selectNumTb[idx]
        self.selectNumTb[idx] = num
        if tmp == nil then
            self:addFleetSelectNum(idx, num)
        else
            self:addFleetSelectNum(idx, num-tmp)
        end
        self.selectNumLb[idx]:setString(num)
        if self.editXBoxTb[idx] and G_isNull(self.editXBoxTb[idx]) == false then
            self.editXBoxTb[idx]:setText(num)
        end
    end
end

function serverSeaWarTeamSetTroopDialogTab3:initSlider(cell,idx,x,y)
    local slider
    local function sliderTouch(handler,object)
        if serverSeaWarTeamVoApi:checkIsPrepare() == false then
            do return end
        end
        if slider then
            local num = math.floor(slider:getValue())
            if self.selectNumTb[idx] ~= num then
                self:refreshFleetSelectNum(idx, num)
                self:refreshSliderMaxValue(idx,self:getMaxNum(idx))
            end
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-2)
    slider:setIsSallow(true)
    slider:setMinimumValue(0)

    local maxNum=self:getMaxNum(idx)
    local sy=y

    local moveX = x+40
    slider:setMinimumValue(0)
    slider:setMaximumValue(maxNum)
    slider:setPosition(ccp(142.5+moveX,sy))
    slider:setTag(99)
    cell:addChild(slider,2)
    if self.sliderTb == nil then
        self.sliderTb = {}
    end
    self.sliderTb[idx] = slider
  
    local function touchAdd()
        if serverSeaWarTeamVoApi:checkIsPrepare() == false then
            do return end
        end
        slider:setValue(slider:getValue()+1)
    end

    local function touchMinus()
        if serverSeaWarTeamVoApi:checkIsPrepare() == false then
            do return end
        end
        if slider:getValue()-1>=0 then
            slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(slider:getPositionX()+slider:getContentSize().width/2+40,sy))
    cell:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-3)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(ccp(slider:getPositionX()-slider:getContentSize().width/2-40,sy))
    cell:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-3)

    slider:setValue(self:getCurNum(idx))

    local function toMaxHandler()
        if serverSeaWarTeamVoApi:checkIsPrepare() == false then
            do return end
        end
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if slider then
            slider:setValue(self:getMaxNum(idx))
        end
    end
    local toMaxItem=GetButtonItem6("newUI_btn1.png",toMaxHandler,getlocal("prop_use_max_num"),G_getLS(20,16))
    toMaxItem:setAnchorPoint(ccp(1,0.5))
    toMaxItem:setPosition(cell:getContentSize().width-15,G_is5x(sy,sy-6))
    toMaxItem:setScale(120/toMaxItem:getContentSize().width)

    local btnMenu=CCMenu:createWithItem(toMaxItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority((-(self.layerNum-1)*20-3))
    cell:addChild(btnMenu,3)
end

function serverSeaWarTeamSetTroopDialogTab3:getSelectFleet()
    local tb = {}
    if self.selectNumTb then
        for k, v in pairs(self.selectNumTb) do
            if v > 0 then
                local tmp = {}
                tmp[1] = self:getTargetFleetKey(k)
                tmp[2] = v
                table.insert(tb, tmp)
            else
                table.insert(tb, {})
            end
        end
    end
    return tb
end

function serverSeaWarTeamSetTroopDialogTab3:dispose()

    serverSeaWarTeamVoApi:setTroop3RefreshFlag(nil)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    G_rp("public/armyGather/armyGatherImage")
end


