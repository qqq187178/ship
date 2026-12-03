acFjjnbhjhTab1 = commonDialog:new()

function acFjjnbhjhTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    G_addFlickerPlist()
    return nc
end

function acFjjnbhjhTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self.isUpdata = false
    self.maskSpList = {}
    self:initView()
    
    self.effSp1 = CCNode:create()
    self.bgLayer:addChild(self.effSp1)
    
    self.effSp2 = CCNode:create()
    self.bgLayer:addChild(self.effSp2)
    return self.bgLayer
end

function acFjjnbhjhTab1:initView()
    self.posY = G_VisibleSizeHeight - 160
    self:initShenHe()
    self:initInfo()
    self:initRewardShow()
    self:initWawaji()
    self:initTrainBtns()
    self:updateUI()
end

function acFjjnbhjhTab1:initInfo()
    local addH = 5
    local titleW = G_VisibleSizeWidth - 40
    local titileH = 120
    if G_isIphone5() == true or G_isIphoneX() == true then
        titileH = 150
        self.posY = self.posY - 30
        addH = 50
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png", CCRect(10, 10, 1, 1), function()end)
    backSprie:setAnchorPoint(ccp(0, 1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, self.posY))
    self.bgLayer:addChild(backSprie)
    
    self.posY = backSprie:getPositionY() - backSprie:getContentSize().height - addH
    
    -- local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    -- lineSp:setScale(backSprie:getContentSize().width/lineSp:getContentSize().width)
    -- lineSp:setPosition(ccp(backSprie:getContentSize().width/2,0))
    -- backSprie:addChild(lineSp)
    
    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"), 24)
    timeTime:setAnchorPoint(ccp(0.5, 1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW * 0.5, titileH - 10))
    backSprie:addChild(timeTime, 3)
    local vo = acFjjnbhjhVoApi:getAcVo()
    if vo then
        local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
        local timeLb = GetTTFLabel(timeStr, 24)
        timeLb:setAnchorPoint(ccp(0.5, 1))
        timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
        backSprie:addChild(timeLb, 3)
        timeLb:setColor(G_ColorYellow)
    end
    
    local desLabel = G_LabelTableView(CCSizeMake(titleW - 20, 50 + addH), getlocal("activity_fjjnbhjh_desc_tab1"), 22, kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0, 0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel, 5)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, self.tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor_Down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc, 1)
end

function acFjjnbhjhTab1:initRewardShow()
    local awardLb = GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"), 25)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    awardLb:setPosition(ccp(G_VisibleSizeWidth * 0.5, self.posY))
    awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb)
    
    self.cellHeght = 90
    self.showList = FormatItem(acFjjnbhjhVoApi:getAcVo().showList, nil, true)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 70, 100), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(35, awardLb:getPositionY() - 130))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)
    
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png", CCRect(20, 20, 10, 10), function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, 100))
    backSprie:setAnchorPoint(ccp(0, 0))
    backSprie:setPosition(ccp(self.tv:getPositionX() - 5, self.tv:getPositionY()))
    self.bgLayer:addChild(backSprie)
end

function acFjjnbhjhTab1:recordHandler()
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData.data.report == nil or #sData.data.report == 0 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                do return end
            end
            
            local record = {}
            if sData.data.report then
                for k, v in pairs(sData.data.report) do
                    if v[3] and v[3] == 1 then
                        desc = self.logStr1
                    else
                        desc = self.logStr2
                    end
                    reward = {}
                    if v[4] then
                        table.insert(reward, FormatItem(v[4][1])[1])
                    end
                    for m, n in pairs(v[2]) do
                        if n.se then
                            n.se2 = n.se
                            n.se = nil
                        end
                        table.insert(reward, FormatItem(n)[1])
                    end
                    local colorTb = {nil, G_ColorYellowPro, nil}
                    table.insert(record, {award = reward, time = v[1], desc = desc, colorTb = colorTb})
                end
            end
            local function sortFunc(a, b)
                if a and b and a.time and b.time then
                    return tonumber(a.time) > tonumber(b.time)
                end
            end
            table.sort(record, sortFunc)
            local recordCount = SizeOfTable(record)
            if recordCount == 0 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_VisibleSizeHeight - 300), CCRect(130, 50, 1, 1), getlocal("activity_customLottery_RewardRecode"), record, false, self.layerNum + 1, confirmHandler, true, 10)
        end
    end
    socketHelper:fjjnbhjh_getReportLog(callback)
end

function acFjjnbhjhTab1:eventHandler(handler, fn, idx, cel)
    
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(self.showList)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(self.cellHeght + 5, self.cellHeght)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local flashNum = acFjjnbhjhVoApi:getAcVo().flickTb[idx + 1]
        local award = self.showList[idx + 1]
        local icon, iconScale
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        icon, iconScale = G_getItemIcon(award, 80, true, self.layerNum, checkTvScroll, self.tv)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(10, 0)
        cell:addChild(icon)
        -- G_addRectFlicker2(icon, 1 / iconScale, 1 / iconScale, flashNum, "b", nil, 10)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acFjjnbhjhTab1:initTrainBtns()
    local vo = acFjjnbhjhVoApi:getAcVo()
    local size = 25
    local addY = 0
    if base.harmonyversion == 1 then
        size = 20
        addY = 10
    end
    if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
        size = size - 4
    end
    
    local strSize = 25
    if G_getCurChoseLanguage() == "ru" or G_getCurChoseLanguage() == "in" then
        strSize = 22
    end
    local function onceTrainHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:trainHandler(1)
    end
    local oneTrainBtn = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", onceTrainHandler, nil, self.btnLab1, strSize, 11)
    oneTrainBtn:setAnchorPoint(ccp(0.5, 0))
    local oneTrainMenu = CCMenu:createWithItem(oneTrainBtn)
    oneTrainMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    oneTrainMenu:setPosition(ccp(self.wawaBkg:getContentSize().width * 0.25, 20 + addY))
    self.wawaBkg:addChild(oneTrainMenu)
    self.oneTrainBtn = oneTrainBtn
    
    local oneCostNode = CCNode:create()
    oneCostNode:setAnchorPoint(ccp(0.5, 0))
    oneTrainBtn:addChild(oneCostNode)
    self.oneCostNode = oneCostNode
    local oneCostLb = GetTTFLabel(vo.cost1, 25)
    oneCostLb:setAnchorPoint(ccp(0, 0))
    oneCostLb:setColor(G_ColorYellowPro)
    oneCostNode:addChild(oneCostLb)
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0, 0))
    oneCostNode:addChild(oneGemsSp)
    local lbWidth = oneCostLb:getContentSize().width + oneGemsSp:getContentSize().width
    oneCostNode:setContentSize(CCSizeMake(lbWidth, 1))
    oneCostLb:setPosition(ccp(0, 0))
    oneGemsSp:setPosition(ccp(oneCostLb:getContentSize().width, 0))
    oneCostNode:setPosition(ccp(oneTrainBtn:getContentSize().width / 2, oneTrainBtn:getContentSize().height))
    
    local function tenTrainHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:trainHandler(2)
    end
    local tenTrainBtn = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", tenTrainHandler, nil, self.btnLab2, strSize, 11)
    tenTrainBtn:setAnchorPoint(ccp(0.5, 0))
    local tenTrainMenu = CCMenu:createWithItem(tenTrainBtn)
    tenTrainMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    tenTrainMenu:setPosition(ccp(self.wawaBkg:getContentSize().width * 0.75, 20 + addY))
    self.wawaBkg:addChild(tenTrainMenu)
    self.tenTrainBtn = tenTrainBtn
    
    local tenCostNode = CCNode:create()
    tenCostNode:setAnchorPoint(ccp(0.5, 0))
    tenTrainBtn:addChild(tenCostNode)
    local tenCostLb = GetTTFLabel(vo.cost2, 25)
    tenCostLb:setAnchorPoint(ccp(0, 0))
    tenCostLb:setColor(G_ColorYellowPro)
    tenCostNode:addChild(tenCostLb)
    local tenGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(0, 0))
    tenCostNode:addChild(tenGemsSp)
    local lbWidth = tenCostLb:getContentSize().width + tenGemsSp:getContentSize().width
    tenCostNode:setContentSize(CCSizeMake(lbWidth, 1))
    tenCostLb:setPosition(ccp(0, 0))
    tenGemsSp:setPosition(ccp(tenCostLb:getContentSize().width, 0))
    tenCostNode:setPosition(ccp(tenTrainBtn:getContentSize().width / 2, tenTrainBtn:getContentSize().height))
    
    local tipsLb = GetTTFLabel(getlocal("activity_fjjnbhjh_tab1_tips", {self.btnLab2}), size)
    tipsLb:setAnchorPoint(ccp(0.5, 0))
    tipsLb:setPosition(ccp(self.wawaBkg:getContentSize().width * 0.5, 135))
    tipsLb:setColor(G_ColorYellowPro)
    self.wawaBkg:addChild(tipsLb)
    
    local shenHedescLb = GetTTFLabel(self.shenheLb, size)
    shenHedescLb:setAnchorPoint(ccp(0.5, 0))
    shenHedescLb:setPosition(ccp(self.wawaBkg:getContentSize().width * 0.5, 5))
    shenHedescLb:setColor(G_ColorYellowPro)
    self.wawaBkg:addChild(shenHedescLb)
end

function acFjjnbhjhTab1:trainHandler(trainType)
    local cost
    local vo = acFjjnbhjhVoApi:getAcVo()
    local isFree = acFjjnbhjhVoApi:isFree()
    if tonumber(trainType) == 1 then
        cost = vo.cost1
    elseif tonumber(trainType) == 2 then
        cost = vo.cost2
    end
    if playerVoApi:getGems() < cost and isFree == false then
        GemsNotEnoughDialog(nil, nil, cost - playerVoApi:getGems(), self.layerNum + 1, cost)
        return
    end
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data then
            print_r(sData, "fjjnbhjh_getreward")
            vo:updateSpecialData(sData.data.fjjnbhjh)
            local content = {}
            local msgContent = {}
            local heroExistStr = ""
            
            if isFree == false then
                local playerGem = playerVoApi:getGems()
                playerGem = playerGem - cost
                playerVoApi:setGems(playerGem)
            end
            
            local bottomStr = ""
            if base.harmonyversion == 1 and sData.data.fjjnbhjh and sData.data.fjjnbhjh.hReward then
                local rd = FormatItem(sData.data.fjjnbhjh.hReward[1])[1]
                G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                bottomStr = getlocal("sh_activity_equipSearch_buy_award", {rd.name, rd.num})
            end
            
            if sData.data.fjjnbhjh.reward then
                for k, v in pairs(sData.data.fjjnbhjh.reward) do
                    if v.se then
                        v.se2 = v.se
                        v.se = nil
                    end
                    local awardTb = FormatItem(v) or {}
                    local reward = awardTb[1]
                    table.insert(content, reward)
                    G_addPlayerAward(reward.type, reward.key, reward.id, reward.num, nil, true)
                end
                
                if isFree == true then
                    local vo = acFjjnbhjhVoApi:getAcVo()
                    if vo and vo.t then
                        vo.t = G_getWeeTs(base.serverTime)
                    end
                end
                
                self.trainType = trainType
                self.content = content
                self.bottomStr = bottomStr
                self:startEffs(trainType == 1)
            end
        else
            self:removeForbidLayer()
        end
    end
    local chouNum = 1
    if trainType == 2 then
        chouNum = 5
    end
    local freeNum = 0
    if isFree == true then
        freeNum = 1
    end
    self:addForbidLayer()
    socketHelper:fjjnbhjh_getreward(chouNum, freeNum, callback)
end

function acFjjnbhjhTab1:addForbidLayer()
    local function touch()
        self:overEffs()
    end
    if self.forbidLayer == nil then
        self.forbidLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer, 10);
    else
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
    end
end

function acFjjnbhjhTab1:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:setPosition(ccp(9999, 0))
    end
end

function acFjjnbhjhTab1:initShenHe()
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acFjjnbhjhVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1 = getlocal("sh_active_Tankjianianhua_btnLab", {1})
        self.btnLab2 = getlocal("sh_active_Tankjianianhua_btnLab", {5})
        self.shenheLb = getlocal("sh_activity_fjjnbhjh_tip")
        self.logStr1 = getlocal("sh_activity_fjjnbhjh_buy1_log")
        self.logStr2 = getlocal("sh_activity_fjjnbhjh_buy2_log")
        self.tabStr = {"", getlocal("sh_activity_fjjnbhjh_tab1_info4"), "\n", getlocal("sh_activity_fjjnbhjh_tab1_info3", {reward.name}), "\n", getlocal("sh_activity_fjjnbhjh_tab1_info2", {reward.name}), "\n", getlocal("sh_activity_fjjnbhjh_tab1_info1", {reward.name})}
    else
        self.btnLab1 = getlocal("activity_fjjnbhjh_tab1_btn", {1})
        self.btnLab2 = getlocal("activity_fjjnbhjh_tab1_btn", {5})
        self.logStr1 = getlocal("activity_fjjnbhjh_tab1_btn", {1})
        self.logStr2 = getlocal("activity_fjjnbhjh_tab1_btn", {5})
        self.shenheLb = ""
        self.tabStr = {"", getlocal("activity_fjjnbhjh_tab1_info3"), "\n", getlocal("activity_fjjnbhjh_tab1_info2"), "\n", getlocal("activity_fjjnbhjh_tab1_info1")}
    end
end

function acFjjnbhjhTab1:initWawaji()
    local bkgY = 35
    if G_isIphone5() == true or G_isIphoneX() == true then
        bkgY = 60
    end
    local bkg = CCSprite:createWithSpriteFrameName("wawa_bkg.png")
    bkg:setAnchorPoint(ccp(0.5, 0))
    bkg:setPosition(ccp(G_VisibleSizeWidth * 0.5, bkgY))
    self.bgLayer:addChild(bkg)
    self.wawaBkg = bkg
    
    local function rewardRecordsHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end
    local recordBtn = GetButtonItem("wawa_history.png", "wawa_history.png", "wawa_history.png", rewardRecordsHandler, 11, nil, nil)
    recordBtn:setScale(0.8)
    local recordMenu = CCMenu:createWithItem(recordBtn)
    recordMenu:setAnchorPoint(ccp(0, 1))
    recordMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    recordMenu:setPosition(ccp(-45, bkg:getContentSize().height - 80))
    bkg:addChild(recordMenu)
    local recordLb = GetTTFLabelWrap(getlocal("serverwar_point_record"), 22, CCSize(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    recordLb:setAnchorPoint(ccp(0.5, 1))
    recordLb:setPosition(recordBtn:getContentSize().width * recordBtn:getScale() / 2, -5)
    recordLb:setScale(1 / recordBtn:getScale())
    recordBtn:addChild(recordLb)
    
    local light1 = CCSprite:createWithSpriteFrameName("wawa_light1.png")
    light1:setAnchorPoint(ccp(0, 1))
    light1:setPosition(ccp(0, 502 - 158))
    bkg:addChild(light1)
    self.light1 = light1
    
    local light2 = CCSprite:createWithSpriteFrameName("wawa_light2.png")
    light2:setAnchorPoint(ccp(0, 1))
    light2:setPosition(ccp(light1:getPositionX(), light1:getPositionY()))
    bkg:addChild(light2)
    self.light2 = light2
    self.light2:setVisible(false)
    
    local light3 = CCSprite:createWithSpriteFrameName("wawa_light1.png")
    light3:setAnchorPoint(ccp(0, 1))
    light3:setPosition(ccp(405, light1:getPositionY()))
    bkg:addChild(light3)
    self.light3 = light3
    
    local light4 = CCSprite:createWithSpriteFrameName("wawa_light2.png")
    light4:setAnchorPoint(ccp(0, 1))
    light4:setPosition(ccp(light3:getPositionX(), light1:getPositionY()))
    bkg:addChild(light4)
    self.light4 = light4
    self.light4:setVisible(false)
    
    --多次
    self.wawaSp_big = CCNode:create()
    self.wawaSp_big:setAnchorPoint(ccp(0.5, 1))
    bkg:addChild(self.wawaSp_big)
    
    local xxSp_big = CCSprite:createWithSpriteFrameName("wawa_big_zhua1.png")
    xxSp_big:setAnchorPoint(ccp(0.5, 1))
    self.wawaSp_big:addChild(xxSp_big)
    self.xxSp_big = xxSp_big
    
    local wlineSp_big = CCSprite:createWithSpriteFrameName("wawa_big_zhua2.png")
    wlineSp_big:setAnchorPoint(ccp(0.5, 1))
    self.wawaSp_big:addChild(wlineSp_big)
    self.wlineSp_big = wlineSp_big
    
    local handSp_big = CCSprite:createWithSpriteFrameName("wawa_big_zhua3.png")
    handSp_big:setAnchorPoint(ccp(0.5, 1))
    self.wawaSp_big:addChild(handSp_big)
    self.handSp_big = handSp_big
    
    local handSp_big2 = CCSprite:createWithSpriteFrameName("wawa_big_zhua3.png")
    handSp_big2:setAnchorPoint(ccp(0, 0))
    handSp_big:addChild(handSp_big2, 2)
    
    local wlzSp_big = CCSprite:createWithSpriteFrameName("wawa_big_zhua5.png")
    wlzSp_big:setAnchorPoint(ccp(0.65, 1))
    wlzSp_big:setPosition(ccp(18, self.handSp_big:getContentSize().height - 62))
    self.handSp_big:addChild(wlzSp_big, 1)
    self.wlzSp_big = wlzSp_big
    
    local wrzSp_big = CCSprite:createWithSpriteFrameName("wawa_big_zhua5.png")
    wrzSp_big:setFlipX(true)
    wrzSp_big:setAnchorPoint(ccp(0.35, 1))
    wrzSp_big:setPosition(ccp(75, wlzSp_big:getPositionY()))
    self.handSp_big:addChild(wrzSp_big, 1)
    self.wrzSp_big = wrzSp_big
    
    local wlzSp_big2 = CCSprite:createWithSpriteFrameName("wawa_big_zhua4.png")
    wlzSp_big2:setAnchorPoint(ccp(0.65, 1))
    wlzSp_big2:setPosition(ccp(35, self.handSp_big:getContentSize().height - 77))
    self.handSp_big:addChild(wlzSp_big2, 1)
    self.wlzSp_big2 = wlzSp_big2
    
    local wrzSp_big2 = CCSprite:createWithSpriteFrameName("wawa_big_zhua4.png")
    wrzSp_big2:setFlipX(true)
    wrzSp_big2:setAnchorPoint(ccp(0.35, 1))
    wrzSp_big2:setPosition(ccp(58, wlzSp_big2:getPositionY()))
    self.handSp_big:addChild(wrzSp_big2, 1)
    self.wrzSp_big2 = wrzSp_big2
    
    local wboxSp2 = CCSprite:createWithSpriteFrameName("wawa_box2.png")
    wboxSp2:setAnchorPoint(ccp(0.5, 0.5))
    wboxSp2:setPosition(ccp(self.handSp_big:getContentSize().width * 0.5, self.handSp_big:getContentSize().height * 0.5 - 80))
    self.handSp_big:addChild(wboxSp2)
    self.wboxSp2 = wboxSp2
    
    --单次
    self.wawaSp = CCNode:create()
    self.wawaSp:setAnchorPoint(ccp(0.5, 1))
    bkg:addChild(self.wawaSp)
    
    local xxSp = CCSprite:createWithSpriteFrameName("wawa_zhua1.png")
    xxSp:setAnchorPoint(ccp(0.5, 1))
    self.wawaSp:addChild(xxSp)
    self.xxSp = xxSp
    
    local wlineSp = CCSprite:createWithSpriteFrameName("wawa_zhua2.png")
    wlineSp:setAnchorPoint(ccp(0.5, 1))
    self.wawaSp:addChild(wlineSp)
    self.wlineSp = wlineSp
    
    local handSp = CCSprite:createWithSpriteFrameName("wawa_zhua3.png")
    handSp:setAnchorPoint(ccp(0.5, 1))
    self.wawaSp:addChild(handSp)
    self.handSp = handSp
    
    local wlzSp = CCSprite:createWithSpriteFrameName("wawa_zhua4.png")
    wlzSp:setAnchorPoint(ccp(0.70, 1))
    wlzSp:setPosition(ccp(5, self.handSp:getContentSize().height - 62))
    self.handSp:addChild(wlzSp)
    self.wlzSp = wlzSp
    
    local wrzSp = CCSprite:createWithSpriteFrameName("wawa_zhua4.png")
    wrzSp:setFlipX(true)
    wrzSp:setAnchorPoint(ccp(0.29, 1))
    wrzSp:setPosition(ccp(71, wlzSp:getPositionY()))
    self.handSp:addChild(wrzSp)
    self.wrzSp = wrzSp
    
    local wboxSp = CCSprite:createWithSpriteFrameName("wawa_box1.png")
    wboxSp:setAnchorPoint(ccp(0.5, 0.5))
    wboxSp:setPosition(ccp(self.handSp:getContentSize().width * 0.5, self.handSp:getContentSize().height * 0.5 - 80))
    self.handSp:addChild(wboxSp)
    self.wboxSp = wboxSp
    
end

function acFjjnbhjhTab1:move_lr(isOne)
    local totalT = 1
    local stX = 100
    local endX = 320
    local randomX = math.random(stX, endX)
    local randomTime = 1
    local CUR_Y = self.wawaSp:getPositionY()
    
    -- print("endX: ",endX,"stX:",stX,"CUR_Y:",CUR_Y,"randomX",randomX,"totalT:",totalT,"randomTime:",randomTime)
    local mvTo_lr1 = CCMoveTo:create(totalT, ccp(endX, CUR_Y))
    local mvTo_lr2 = CCMoveTo:create(totalT, ccp(stX, CUR_Y))
    local acArr_lr1 = CCArray:create()
    
    if isOne == true then
        randomTime = randomX / endX * totalT
        local mvTo_lr3 = CCMoveTo:create(randomTime, ccp(randomX, CUR_Y))
        acArr_lr1:addObject(mvTo_lr1)
        acArr_lr1:addObject(mvTo_lr3)
        local seq_lr1 = CCSequence:create(acArr_lr1)
        self.wawaSp:runAction(seq_lr1)
    else
        randomTime = randomX / endX * totalT
        local mvTo_lr3 = CCMoveTo:create(randomTime, ccp(randomX, CUR_Y))
        acArr_lr1:addObject(mvTo_lr2)
        acArr_lr1:addObject(mvTo_lr3)
        local seq_lr1 = CCSequence:create(acArr_lr1)
        self.wawaSp_big:runAction(seq_lr1)
    end
    
    return totalT + randomTime
end

function acFjjnbhjhTab1:move_ud(delayTime, isOne)
    local totalT = 1
    local totalH = 80
    local MOVE_Y = self.handSp:getPositionY() - totalH
    local CUR_H = self.wlineSp:getContentSize().height
    local SCALE_Y = (CUR_H + totalH) / CUR_H
    
    -- print("MOVE_Y:",MOVE_Y,"CUR_H:",CUR_H,"SCALE_Y:",SCALE_Y)
    local function callFun()
        local CUR_X = self.handSp:getPositionX()
        local mvTo_ud1 = CCMoveTo:create(totalT, ccp(CUR_X, MOVE_Y))
        local acArr_ud2 = CCArray:create()
        acArr_ud2:addObject(mvTo_ud1)
        local seq_ud2 = CCSequence:create(acArr_ud2)
        if isOne == true then
            self.handSp:runAction(seq_ud2)
        else
            self.handSp_big:runAction(seq_ud2)
        end
        
    end
    local acCallFunc = CCCallFunc:create(callFun)
    local acDelay = CCDelayTime:create(delayTime)
    local scale_ud1 = CCScaleTo:create(totalT, 1, SCALE_Y)
    local acArr_ud1 = CCArray:create()
    acArr_ud1:addObject(acDelay)
    acArr_ud1:addObject(acCallFunc)
    acArr_ud1:addObject(scale_ud1)
    local seq_ud1 = CCSequence:create(acArr_ud1)
    if isOne == true then
        self.wlineSp:runAction(seq_ud1)
    else
        self.wlineSp_big:runAction(seq_ud1)
    end
    
    return delayTime + totalT
end

function acFjjnbhjhTab1:showAwardPanel(delayTime, isOne)
    local totalT = 1
    local MOVE_Y = self.handSp:getPositionY()
    
    local function callFun()
        
        local CUR_X = self.handSp:getPositionX()
        local mvTo_ud1 = CCMoveTo:create(totalT, ccp(CUR_X, MOVE_Y))
        local acArr_ud2 = CCArray:create()
        acArr_ud2:addObject(mvTo_ud1)
        local seq_ud2 = CCSequence:create(acArr_ud2)
        if isOne == true then
            self.wboxSp:setVisible(true)
            self.wboxSp2:setVisible(false)
            self.handSp:runAction(seq_ud2)
        else
            self.wboxSp:setVisible(false)
            self.wboxSp2:setVisible(true)
            self.handSp_big:runAction(seq_ud2)
        end
    end
    local acCallFunc = CCCallFunc:create(callFun)
    local acDelay = CCDelayTime:create(delayTime)
    local scale_ud1 = CCScaleTo:create(totalT, 1, 1)
    local acArr_ud1 = CCArray:create()
    acArr_ud1:addObject(acDelay)
    acArr_ud1:addObject(acCallFunc)
    acArr_ud1:addObject(scale_ud1)
    local seq_ud1 = CCSequence:create(acArr_ud1)
    if isOne == true then
        self.wlineSp:runAction(seq_ud1)
    else
        self.wlineSp_big:runAction(seq_ud1)
    end
    
    return delayTime + totalT
end

function acFjjnbhjhTab1:zhua(delayTime, isOne)
    local totalT = 0.3
    local addT = 0.2
    
    local acDelay1 = CCDelayTime:create(delayTime)
    local rotate1 = CCRotateBy:create(totalT, 90)
    local reverseBy1 = rotate1:reverse()
    local acArr1 = CCArray:create()
    acArr1:addObject(acDelay1)
    acArr1:addObject(rotate1)
    acArr1:addObject(reverseBy1)
    local seq1 = CCSequence:create(acArr1)
    if isOne == true then
        self.wlzSp:runAction(seq1)
    else
        self.wlzSp_big:runAction(seq1)
    end
    
    local acDelay2 = CCDelayTime:create(delayTime)
    local rotate2 = CCRotateBy:create(totalT, -90)
    local reverseBy2 = rotate2:reverse()
    local acArr2 = CCArray:create()
    acArr2:addObject(acDelay2)
    acArr2:addObject(rotate2)
    acArr2:addObject(reverseBy2)
    local seq2 = CCSequence:create(acArr2)
    if isOne == true then
        self.wrzSp:runAction(seq2)
    else
        self.wrzSp_big:runAction(seq2)
    end
    
    local acDelay3 = CCDelayTime:create(delayTime)
    local rotate3 = CCRotateBy:create(totalT + addT, 90)
    local reverseBy3 = rotate3:reverse()
    local acArr3 = CCArray:create()
    acArr3:addObject(acDelay3)
    acArr3:addObject(rotate3)
    acArr3:addObject(reverseBy3)
    local seq3 = CCSequence:create(acArr3)
    if isOne == false then
        self.wlzSp_big2:runAction(seq3)
    end
    
    local acDelay4 = CCDelayTime:create(delayTime)
    local rotate4 = CCRotateBy:create(totalT + addT, -90)
    local reverseBy4 = rotate4:reverse()
    local acArr4 = CCArray:create()
    acArr4:addObject(acDelay4)
    acArr4:addObject(rotate4)
    acArr4:addObject(reverseBy4)
    local seq4 = CCSequence:create(acArr4)
    if isOne == false then
        self.wrzSp_big2:runAction(seq4)
    end
    
    return delayTime + totalT * 2 + addT
end

function acFjjnbhjhTab1:startEffs(isOne)
    self.isPlaying = true
    if isOne == true then
        self.wawaBkg:reorderChild(self.wawaSp_big, 1)
        self.wawaBkg:reorderChild(self.wawaSp, 2)
    else
        self.wawaBkg:reorderChild(self.wawaSp_big, 2)
        self.wawaBkg:reorderChild(self.wawaSp, 1)
    end
    local dt = 0
    -- print("左右移动")
    dt = self:move_lr(isOne)
    -- print("下拉")
    dt = self:move_ud(dt, isOne)
    -- print("抓")
    dt = self:zhua(dt, isOne)
    -- print("上提")
    dt = self:showAwardPanel(dt, isOne)
    -- print("显示奖励")
    
    local acArr = CCArray:create()
    local function callback1()
        self:overEffs()
    end
    local callFunc1 = CCCallFunc:create(callback1)
    local delay = CCDelayTime:create(dt)
    acArr:addObject(delay)
    acArr:addObject(callFunc1)
    local seq = CCSequence:create(acArr)
    self.effSp1:runAction(seq)
end

function acFjjnbhjhTab1:stopEffs()
    self:removeForbidLayer()
    self:updateUI()
end

function acFjjnbhjhTab1:overEffs()
    self:stopEffs()
    self:showAward(self.content, self.bottomStr)
    -- if self.trainType==1 then
    --     require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    --     acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,550),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),self.bottomStr,"",self.content,false,self.layerNum+1,nil,getlocal("confirm"),nil,nil,nil,nil,true,false)
    -- elseif self.trainType==2 then
    --     if self.content and SizeOfTable(self.content)>0 then
    --         require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    --         acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),"",self.content,nil,true,self.layerNum+1,function()end,true,true,nil,true,nil,nil,nil,nil,nil,nil,nil,nil,nil,self.bottomStr)
    --     end
    -- end
end

function acFjjnbhjhTab1:lightFlash()
    if self.isPlaying then
        if self.isLight then
            self.isLight = false
            self.light1:setVisible(true)
            self.light2:setVisible(false)
            self.light3:setVisible(true)
            self.light4:setVisible(false)
        else
            self.isLight = true
            self.light1:setVisible(false)
            self.light2:setVisible(true)
            self.light3:setVisible(false)
            self.light4:setVisible(true)
        end
    end
end

function acFjjnbhjhTab1:tick()
    self:lightFlash()
    local function callback()
        self:lightFlash()
    end
    local callFunc = CCCallFunc:create(callback)
    local delay = CCDelayTime:create(0.25)
    local acArr = CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc)
    acArr:addObject(delay)
    acArr:addObject(callFunc)
    acArr:addObject(delay)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    self.effSp2:runAction(seq)
    
    if acFjjnbhjhVoApi:isToday() == false then
        -- print("isFree=============true")
        if self.oneTrainBtn and self.tenTrainBtn then
            tolua.cast(self.oneTrainBtn:getChildByTag(11), "CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            if self.oneCostNode then
                self.oneCostNode:setVisible(false)
            end
            self.tenTrainBtn:setEnabled(false)
        end
    end
end

function acFjjnbhjhTab1:updateUI()
    if self.bgLayer == nil then
        do return end
    end
    self.isPlaying = false
    if self.oneTrainBtn and self.tenTrainBtn then
        if acFjjnbhjhVoApi:isToday() == false then
            tolua.cast(self.oneTrainBtn:getChildByTag(11), "CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            if self.oneCostNode then
                self.oneCostNode:setVisible(false)
            end
            self.tenTrainBtn:setEnabled(false)
        else
            if self.oneTrainBtn and self.oneTrainBtn:getChildByTag(11) then
                tolua.cast(self.oneTrainBtn:getChildByTag(11), "CCLabelTTF"):setString(self.btnLab1)
            end
            if self.oneCostNode then
                self.oneCostNode:setVisible(true)
            end
            self.tenTrainBtn:setEnabled(true)
        end
    end

    if self.effSp1 then
        self.effSp1:stopAllActions()
    end 
    
    if self.wawaSp then
        self.bgLayer:stopAllActions()
        self.wawaSp:stopAllActions()
        self.wlineSp:stopAllActions()
        self.handSp:stopAllActions()
        self.wlzSp:stopAllActions()
        self.wrzSp:stopAllActions()
        
        self.wawaSp_big:stopAllActions()
        self.wlineSp_big:stopAllActions()
        self.handSp_big:stopAllActions()
        self.wlzSp_big:stopAllActions()
        self.wrzSp_big:stopAllActions()
        self.wlzSp_big2:stopAllActions()
        self.wrzSp_big2:stopAllActions()
        
        self.wawaSp:setPosition(ccp(self.wawaBkg:getContentSize().width * 0.3, self.wawaBkg:getContentSize().height - 28))
        self.wlineSp:setPosition(self.wawaSp:getContentSize().width * 0.5, self.wawaSp:getContentSize().height - 23)
        self.wlineSp:setScale(1)
        self.handSp:setPosition(ccp(self.wlineSp:getPositionX(), self.wlineSp:getPositionY() - self.wlineSp:getContentSize().height))
        self.wlzSp:setRotation(0)
        self.wrzSp:setRotation(0)
        self.wboxSp:setVisible(false)
        self.wboxSp2:setVisible(false)
        self.xxSp:setPosition(ccp(self.wawaSp:getContentSize().width * 0.5, self.wawaSp:getContentSize().height))
        
        self.wawaSp_big:setPosition(ccp(self.wawaBkg:getContentSize().width * 0.7, self.wawaBkg:getContentSize().height - 28))
        self.wlineSp_big:setPosition(self.wawaSp:getContentSize().width * 0.5, self.wawaSp:getContentSize().height - 23)
        self.wlineSp_big:setScale(1)
        self.handSp_big:setPosition(ccp(self.wlineSp:getPositionX(), self.wlineSp_big:getPositionY() - self.wlineSp_big:getContentSize().height))
        self.wlzSp_big:setRotation(0)
        self.wrzSp_big2:setRotation(0)
        self.wlzSp_big2:setRotation(0)
        self.wrzSp_big:setRotation(0)
        self.xxSp_big:setPosition(ccp(self.wawaSp_big:getContentSize().width * 0.5, self.wawaSp_big:getContentSize().height))
        
        -- self.wawaSp:setVisible(true)
        -- self.wawaSp_big:setVisible(true)
    end
end

function acFjjnbhjhTab1:disposeRewardLayer()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquipGetBigBg.jpg")
    self:clearChildLayer()
    
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
    end
end

function acFjjnbhjhTab1:clearChildLayer()
    if self.addParticleTb then
        for k, v in pairs(self.addParticleTb) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end
        end
        self.addParticleTb = nil
    end
    
    if self.childLayer then
        self.childLayer:removeAllChildrenWithCleanup(true)
        self.childLayer:removeFromParentAndCleanup(true)
        self.childLayer = nil
    end
end

function acFjjnbhjhTab1:showAward(item, bottomStr)
    if self.rewardLayer == nil then
        self.rewardLayer = CCLayer:create()
        sceneGame:addChild(self.rewardLayer, self.layerNum + 1)
        
        local function callback()
            
        end
        local sceneSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function ()end)
        sceneSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
        sceneSp:setAnchorPoint(ccp(0, 0))
        sceneSp:setPosition(ccp(0, 0))
        sceneSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.rewardLayer:addChild(sceneSp)
        if G_isIphone5() == true or G_isIphoneX() == true then
            sceneSp:setScaleY(1.2)
        end
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local bigBg = LuaCCSprite:createWithFileName("public/superEquip/superEquipGetBigBg.jpg", callback)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bigBg:setAnchorPoint(ccp(0.5, 0.5))
        bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
        self.rewardLayer:addChild(bigBg)
        local fadeTo = CCFadeTo:create(1.5, 100)
        local fadeBack = CCFadeTo:create(1.5, 255)
        local acArr = CCArray:create()
        acArr:addObject(fadeTo)
        acArr:addObject(fadeBack)
        local seq = CCSequence:create(acArr)
        bigBg:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        bigBg:runAction(CCRepeatForever:create(seq))
        
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGetBg.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2 - 200))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS)
    end
    self:clearChildLayer()
    self.childLayer = CCLayer:create()
    self.rewardLayer:addChild(self.childLayer)
    self.addParticleTb = {}
    
    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS, 10)
        table.insert(self.addParticleTb, particleS)
        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS2, 11)
        table.insert(self.addParticleTb, particleS2)
    end
    
    local function callback2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS, 12)
        table.insert(self.addParticleTb, particleS)
    end
    
    -- 抽奖的亮晶晶特效
    local function showLotteryStarParticle(parent)
        if parent then
            -- 按钮点击加粒子特效
            local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            starParticleS:setPosition(getCenterPoint(parent))
            starParticleS:setScale(1.5)
            parent:addChild(starParticleS, 5)
            table.insert(self.addParticleTb, starParticleS)
        end
    end
    
    -- 抽奖的亮晶晶特效
    local function showBgParticle(parent, pos, equipID, order)
        if parent then
            local equipCfg = superEquipVoApi:getEquipCfgById(equipID)
            local color = 1
            if equipCfg then
                color = equipCfg.color
            end
            local particleName = "public/superEquip/superEquipGetwhite.plist"
            if color == 2 then
                particleName = "public/superEquip/superEquipGetgreen.plist"
            elseif color == 3 then
                particleName = "public/superEquip/superEquipGetblue.plist"
            elseif color == 4 then
                particleName = "public/superEquip/superEquipGetpurple.plist"
            elseif color == 5 then
                particleName = "public/superEquip/superEquipGetyellow.plist"
            end
            local starParticleS = CCParticleSystemQuad:create(particleName)
            starParticleS:setPosition(pos)
            parent:addChild(starParticleS, order)
            table.insert(self.addParticleTb, starParticleS)
        end
    end
    
    local callFunc1 = CCCallFunc:create(callback1)
    local callFunc2 = CCCallFunc:create(callback2)
    
    local acArr = CCArray:create()
    local function callback3()
        local titleBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
        titleBg:setPosition(self.rewardLayer:getContentSize().width / 2 + 20, self.rewardLayer:getContentSize().height - 120)
        self.childLayer:addChild(titleBg)
        
        local gsize = 30
        if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
            gsize = 16
        end
        
        local lb = GetTTFLabel(getlocal("superEquipLimit_tab1_get_new_title"), gsize)
        lb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(lb)
        
        if bottomStr and bottomStr ~= "" then
            local bottomLb = GetTTFLabel(bottomStr, 22)
            bottomLb:setColor(G_ColorEquipBlue)
            bottomLb:setAnchorPoint(ccp(0.5, 0.5))
            bottomLb:setPosition(ccp(titleBg:getContentSize().width * 0.5, -40))
            titleBg:addChild(bottomLb)
        end
        
        local function callback31()
            local function ok(...)
                self:disposeRewardLayer()
                self.isUpdata = true
                self:updateUI()
            end
            
            local okItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", ok, nil, getlocal("coverFleetBack"), 25)
            local okBtn = CCMenu:createWithItem(okItem)
            okBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
            okBtn:setAnchorPoint(ccp(0.5, 0.5))
            okBtn:setPosition(ccp(G_VisibleSizeWidth / 2, 100))
            self.childLayer:addChild(okBtn, 11)
        end
        local gsize = 28
        if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
            gsize = 20
        end
        
        -- local mIcon=G_getItemIcon(item[1],gsize,true,self.layerNum)
        
        local posCfg, iconSc
        if SizeOfTable(item) == 1 then
            posCfg = {{G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2 + 50}}
            iconSc = 1.2
        else
            posCfg = {
                {G_VisibleSizeWidth / 2 - 200, G_VisibleSizeHeight / 2 + 100 - 30},
                {G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2 + 250 - 30},
                {G_VisibleSizeWidth / 2 + 200, G_VisibleSizeHeight / 2 + 100 - 30},
                {G_VisibleSizeWidth / 2 - 130, G_VisibleSizeHeight / 2 - 120 - 30},
            {G_VisibleSizeWidth / 2 + 130, G_VisibleSizeHeight / 2 - 120 - 30}}
            iconSc = 1
        end
        
        local index = 1
        local equipIdTb = {}
        
        local function showItemInfo(tag)
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
            local smallDialog = superEquipInfoDialog:new()
            smallDialog:init(self.layerNum + 1, equipIdTb[tag], 4)
        end
        
        local gsize = 25
        if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
            gsize = 20
        end
        
        for k, v in pairs(item) do
            for i = 1, v.num do
                local mIcon = G_getItemIcon(v, 100, true, self.layerNum + 1)
                mIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
                table.insert(equipIdTb, v.key)
                mIcon:setTag(index)
                if mIcon then
                    mIcon:setScale(0)
                    mIcon:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
                    
                    if v.type == "pl" then
                        -- 装备名称
                        local nameStr, descStr, typeStr, privilegeStr, colorStr = planeVoApi:getSkillInfoById(v.key, true)
                        local skillNameLb = GetTTFLabelWrap(nameStr, 25, CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                        skillNameLb:setAnchorPoint(ccp(0.5, 1))
                        skillNameLb:setPosition(ccp(mIcon:getContentSize().width / 2, -5))
                        mIcon:addChild(skillNameLb, 2)
                        local scfg, gcfg = planeVoApi:getSkillCfgById(v.key)
                        local color = planeVoApi:getColorByQuality(gcfg.color)
                        skillNameLb:setColor(color)
                    end
                    
                    self.childLayer:addChild(mIcon, 20 + index)
                    local ccMoveTo = CCMoveTo:create(0.2, CCPointMake(posCfg[index][1], posCfg[index][2]))
                    local ccScaleTo = CCScaleTo:create(0.2, iconSc)
                    local callFunc3 = CCCallFuncN:create(callback31)
                    local moveAndScaleArr = CCArray:create()
                    moveAndScaleArr:addObject(ccMoveTo)
                    moveAndScaleArr:addObject(ccScaleTo)
                    local moveAndScaleSpawn = CCSpawn:create(moveAndScaleArr)
                    local function addParticle(icon)
                        local tag = icon:getTag()
                        showLotteryStarParticle(icon)
                        showBgParticle(self.childLayer, ccp(icon:getPosition()), equipIdTb[tag], 10 + tag)
                    end
                    local callFunParticle = CCCallFuncN:create(addParticle)
                    local iconAcArr = CCArray:create()
                    iconAcArr:addObject(moveAndScaleSpawn)
                    iconAcArr:addObject(callFunParticle)
                    index = index + 1
                    if index > SizeOfTable(posCfg) then
                        index = 1
                        iconAcArr:addObject(callFunc3)
                    end
                    local seq = CCSequence:create(iconAcArr)
                    mIcon:runAction(seq)
                end
            end
        end
    end
    local callFunc3 = CCCallFunc:create(callback3)
    local delay = CCDelayTime:create(0.5)
    acArr:addObject(callFunc1)
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    acArr:addObject(callFunc3)
    local seq = CCSequence:create(acArr)
    self.rewardLayer:runAction(seq)
    
    -- require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    -- acMingjiangpeiyangSmallDialog:showRewardItemDialog("TankInforPanel.png",CCSizeMake(550,450),CCRect(130, 50, 1, 1),getlocal("BossBattle_lookReward"),award,false,self.layerNum+1,callFun)
end

function acFjjnbhjhTab1:dispose()
    G_removeFlickerPlist()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
