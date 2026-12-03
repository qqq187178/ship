acCzzjTab1 = {}

function acCzzjTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.award = {}
    self.chipNumLbs = {}
    self.chipSps = {}
    
    return nc
end

function acCzzjTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    return self.bgLayer
end

function acCzzjTab1:initView()
    local acVo = acCzzjVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local function touchDialog()
        if(next(self.award) ~= nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            
            self:mergeReward()
            G_showRewardTip(self.award,true,_,_,_,self.bgLayer)
            self.multiCostBtn:setEnabled(true)
            self.oneCostBtn:setEnabled(true)
            self:updateUI()
            self.award = {}
            
            for i = 1, 4 do
                self.chipSps[i]:stopAllActions()
                self.chipSps[i]:setScale(1)
                self.chipNumLbs[i]:stopAllActions()
                self.chipNumLbs[i]:setScale(1)
            end
            self.midBoxSp:stopAllActions()
            self.midBoxSp:setScale(1)
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
    local rect = CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setIsSallow(false) -- 点击事件透下去
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg, 10)
    
    -------------------------------------------------------------------
    local mH = 1136
    local chipPos = {
        {106, G_SH - (mH -  G_isIPad(793,693))},
        {542, G_SH - (mH -  G_isIPad(793,693))},
        {106, G_SH - (mH -  G_isIPad(445,345))},
        {542, G_SH - (mH - G_isIPad(445,345))},
    }
    
    local firstDiscount = 1
    if(acVo.wheel == 0)then
        firstDiscount = acVo.firstDiscount
    end
    for i = 1, 4 do
        -- local chipBg = CCNode:create()
        -- chipBg:setContentSize(CCSizeMake(142, 142))
        -- chipBg:setAnchorPoint(ccp(0.5, 0.5))
        -- self.bgLayer:addChild(chipBg, 1)
        -- chipBg:setPosition(ccp(chipPos[i][1], chipPos[i][2]))
        
        local function clickBoxHandler()
            local titleStr=getlocal("activity_czzj_award_title1")
		    local desStr=getlocal("activity_nationalDay_tab1_award_desc")
            local sbReward = FormatItem(acVo.pool1,nil,true)
            local btnTb={{name=getlocal("confirm"),callback=function()end}}
		    bagVoApi:showPropDisplaySmallDialog( self.layerNum+1,sbReward,titleStr,desStr,btnTb)
            -- G_showReward(acVo.pool1, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("activity_czzj_award_title1"))
        end
        local chipSp = LuaCCSprite:createWithSpriteFrameName("acCzzj_chip" .. i .. ".png", clickBoxHandler)
        chipSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        chipSp:setAnchorPoint(ccp(0.5, 0.5))
        chipSp:setPosition(chipPos[i][1], chipPos[i][2])
        self.bgLayer:addChild(chipSp, 1)
        -- chipSp:setScale(0.8)
        self.chipSps[i] = chipSp
        
        local chipNumLb = GetTTFLabel(acVo.s[i] .. "/"..acVo.numNeed[i] * firstDiscount + acVo.numAdd[i] * acVo.wheel, 20)
        chipNumLb:setAnchorPoint(ccp(0.5, 0.5))
        -- awardLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(chipNumLb, 1)
        chipNumLb:setPosition(ccp(chipPos[i][1], chipPos[i][2] - 93))
        self.chipNumLbs[i] = chipNumLb
    end
    
    local firstDiscountLb = GetTTFLabelWrap(getlocal("activity_czzj_first_discount_desc"), 22,CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    firstDiscountLb:setAnchorPoint(ccp(0.5, 0.5))
    firstDiscountLb:setColor(ccc3(228,130,110))
    self.bgLayer:addChild(firstDiscountLb)
    firstDiscountLb:setPosition(ccp(G_VisibleSizeWidth / 2, 252))
    firstDiscountLb:setVisible(false)
    self.firstDiscountLb = firstDiscountLb
    
    -------------------------------------------------------------------
    -- local midBoxBg = CCSprite:createWithSpriteFrameName("acCzzj_big_bg" .. acVo.color .. ".png")
    -- midBoxBg:setAnchorPoint(ccp(0.5, 0.5))
    -- midBoxBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 550 - yPosOffset / 2)
    -- self.bgLayer:addChild(midBoxBg, 1)
    
    -- if(#FormatItem(acVo.pool2) > 1)then
    --     local function clickMidBoxHandler()
    --         G_showReward(acVo.pool2, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("activity_czzj_award_title2"))
    --     end
    --     local midBoxSp = LuaCCSprite:createWithSpriteFrameName("acCzzj_big_chip.png", clickMidBoxHandler)
    --     midBoxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    --     midBoxSp:setAnchorPoint(ccp(0.5, 0.5))
    --     midBoxSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 550 - yPosOffset / 2)
    --     self.bgLayer:addChild(midBoxSp, 1)
    --     -- midBoxSp:setScale(2)
    --     self.midBoxSp = midBoxSp
    -- else
    --     local reward = FormatItem(acVo.pool2)[1]
    --     print_r(reward)
    --     if reward.type == "se2" then
    --         reward.iconbg = ""
    --     end
    --     local bigRewardIcon = G_getItemIcon(reward, 150, true, self.layerNum)
    --     bigRewardIcon:setAnchorPoint(ccp(0.5, 0.5))
    --     bigRewardIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    --     self.bgLayer:addChild(bigRewardIcon, 1)
    --     bigRewardIcon:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 550 - yPosOffset / 2)
    --     self.midBoxSp = bigRewardIcon
    -- end
    
    -------------------------------------------------------------------
    local function clickLogHandler()
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                print_r(sData, "getReportLog")
                if sData.data.report == nil or #sData.data.report == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                    do return end
                end
                
                local record = {}
                if sData.data.report then
                    for k, v in pairs(sData.data.report) do
                        if v[3] and v[3] == 1 then
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_czzj_one")-- .. "("..getlocal("activity_czzj_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_czzj_one")-- .. "("..getlocal("activity_czzj_log", {v[4]}) .. ")"
                            end
                        else
                            if(base.harmonyversion == 1)then
                                desc = getlocal("sh_activity_czzj_multi", {v[3]})-- .. "("..getlocal("activity_czzj_log", {v[4]}) .. ")"
                            else
                                desc = getlocal("activity_czzj_multi", {v[3]})-- .. "("..getlocal("activity_czzj_log", {v[4]}) .. ")"
                            end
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
        socketHelper:czzj_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("adj_icon_record.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    -- logSp:setScale(0.8)
    logSp:setAnchorPoint(ccp(1, 0.5))
    logSp:setPosition(G_VisibleSizeWidth - 5, G_VisibleSizeHeight - 285)
    self.bgLayer:addChild(logSp, 1)
    
    -- local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
    -- logLb:setAnchorPoint(ccp(0.5, 1))
    -- -- logLb:setColor(G_ColorYellowPro)
    -- self.bgLayer:addChild(logLb, 1)
    -- logLb:setPosition(ccp(G_VisibleSizeWidth - 70, G_VisibleSizeHeight - 380))
    -------------------------------------------------------------------
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(165, 125-20))
    
    local oneCostLb = GetTTFLabel(tostring(acVo.cost1), 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(165, 125-20))
    self.oneCostLb = oneCostLb
    
    local function oneCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        local function czzjLottery()
            local free = 0
            if(acCzzjVoApi:isFree() == true)then
                free = 1
            end
            local function czzjLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "czzjLotteryCallback")
                if ret == true then
                    acCzzjVoApi:daDian(1)
                    acVo:updateSpecialData(sData.data.czzj)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.czzj.hReward then
                        local rd = FormatItem(sData.data.czzj.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for kk, vv in pairs(sData.data.czzj.reward) do
                        if(#vv > 2)then
                            acCzzjVoApi:daDian(3)
                        end
                        for k, v in pairs(vv) do
                            local obj = FormatItem(v)[1]
                            table.insert(self.award, obj)
                            if obj.type == "h" then
                                heroVoApi:addSoul(obj.key, tonumber(obj.num))
                            else
                                G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                            end
                        end
                    end
                    
                    if(free == 0)then
                        playerVoApi:setGems(playerVoApi:getGems() - acVo.cost1)
                    end
                    
                    local function callback(...)
                        self:mergeReward()
                        G_showRewardTip(self.award,true,_,_,_,self.bgLayer)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end
                    
                    self:play(sData.data.czzj.reward, callback)
                end
            end
            socketHelper:czzj_lottery(free, 1, czzjLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            czzjLottery()
        end
        
        if playerVo.gems < tonumber(acVo.cost1) and acCzzjVoApi:isFree() == false then
            local num = tonumber(acVo.cost1) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost1), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local oneCostBtn = GetButtonItem("newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", oneCost, 6, getlocal("activity_czzj_one"), 22, 7)
    oneCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    -- oneCostBtn:setScale(0.9)
    self.oneCostBtn = oneCostBtn
    local oneCostMenu = CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    oneCostMenu:setPosition(ccp(170, 75-20))
    self.bgLayer:addChild(oneCostMenu)
    
    local tenGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(470, 125-20))
    
    local tenCostLb = GetTTFLabel(tostring(acVo.cost2), 22)
    tenCostLb:setAnchorPoint(ccp(0, 0.5))
    tenCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(470, 125-20))
    self.tenCostLb = tenCostLb
    
    local function multiCost()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        local function czzjLottery()
            local function czzjLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "czzjLotteryCallback")
                if ret == true then
                    acCzzjVoApi:daDian(2)
                    acVo:updateSpecialData(sData.data.czzj)
                    self.award = {}
                    if base.harmonyversion == 1 and sData.data.czzj.hReward then
                        local rd = FormatItem(sData.data.czzj.hReward[1])[1]
                        table.insert(self.award, rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end
                    for kk, vv in pairs(sData.data.czzj.reward) do
                        if(#vv > 2)then
                            acCzzjVoApi:daDian(3)
                        end
                        
                        for k, v in pairs(vv) do
                            local obj = FormatItem(v)[1]
                            table.insert(self.award, obj)
                            if obj.type == "h" then
                                heroVoApi:addSoul(obj.key, tonumber(obj.num))
                            else
                                G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                            end
                        end
                    end
                    
                    playerVoApi:setGems(playerVoApi:getGems() - acVo.cost2)
                    
                    local function callback(...)
                        self:mergeReward()
                        G_showRewardTip(self.award,true,_,_,_,self.bgLayer)
                        self.multiCostBtn:setEnabled(true)
                        self.oneCostBtn:setEnabled(true)
                        self:updateUI()
                        self.award = {}
                    end
                    
                    self:play(sData.data.czzj.reward, callback)
                end
            end
            local free = 0
            if(acCzzjVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:czzj_lottery(free, 10, czzjLotteryCallback)
            self.multiCostBtn:setEnabled(false)
            self.oneCostBtn:setEnabled(false)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function touchBuy()
            czzjLottery()
        end
        
        local acVo = acCzzjVoApi:getAcVo()
        if acCzzjVoApi:isFree() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
            do return end
        end
        
        if playerVo.gems < tonumber(acVo.cost2) then
            local num = tonumber(acVo.cost2) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.cost2), playerVo.gems, num}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end
    local multiCostBtn = GetButtonItem("newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", multiCost, 8, getlocal("activity_czzj_multi"), 22, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    -- multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(480, 75-20))
    self.bgLayer:addChild(multiCostMenu)
    
    -------------------------------------------------------------------
    -- local blackBg = CCSprite:createWithSpriteFrameName("acCzzj_black.jpg")
    -- blackBg:setAnchorPoint(ccp(0.5, 1))
    -- self.bgLayer:addChild(blackBg, -1)
    -- blackBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    -- blackBg:setScaleX(640 / blackBg:getContentSize().width)
    -- blackBg:setScaleY((G_VisibleSizeHeight) / blackBg:getContentSize().height)
    
    local bg = CCSprite:create("public/acCzzj/acCzzj_bg.png")
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - G_isIPad(-21,79))-- - yPosOffset / 2)
    self.bgLayer:addChild(bg, -1)
    
    local fl = G_addSp(self.bgLayer,ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 230),"ac_czzj_cz_fl.png",{anchorCcp = ccp(0.5,0.5)})
    local midDescLb = GetTTFLabelWrap(getlocal("activity_czzj_mid_desc"), 20,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    midDescLb:setAnchorPoint(ccp(0.5, 0.5))
    -- midDescLb:setColor(G_subTitleColor)
    self.bgLayer:addChild(midDescLb, 1)

    midDescLb:setPosition(ccp(G_VisibleSizeWidth / 2,G_getPy(fl)))
    -------------------------------------------------------------------
    -- local midIconBg = CCSprite:createWithSpriteFrameName("acXpzp_mid_icon_bg.png")
    -- midIconBg:setAnchorPoint(ccp(0.5, 0.5))
    -- self.bgLayer:addChild(midIconBg)
    -- midIconBg:setPosition(ccp(G_VisibleSizeWidth / 2, (G_VisibleSizeHeight - 378 - yPosOffset / 2 + G_VisibleSizeHeight - 714 - yPosOffset / 2) / 2))
    
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward(acCzzjVoApi.name)
        local reward = FormatItem(rewardData)[1]
        
        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)
        
        local shenHeLb = GetTTFLabel(getlocal("sh_activity_czzj_shenHeDesc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb,3)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, 20))
        shenHeLb:setColor(ccc3(118,125,135))
        
        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7), "CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_czzj_one"))
        
        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9), "CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_czzj_multi"))
        
        oneGemsSp:setPositionY(oneGemsSp:getPositionY() + 8)
        oneCostLb:setPositionY(oneCostLb:getPositionY() + 8)
        tenGemsSp:setPositionY(tenGemsSp:getPositionY() + 8)
        tenCostLb:setPositionY(tenCostLb:getPositionY() + 8)
        oneCostMenu:setPositionY(oneCostMenu:getPositionY() + 13)
        multiCostBtn:setPositionY(multiCostBtn:getPositionY() + 13)
    end
    local changeFunc = function()
        acCzzjVoApi:showSelectRSD(self.layerNum + 5,function(index) 
            self:refreshChooseReward()
        end)
    end
    self.changeBtn = G_addBtn(self.bgLayer,self.layerNum + 1,ccp(G_SW / 2, G_isIPad(G_SH- 614,G_SH- 714)),nil,"ac_czzj_btn_chagge.png","ac_czzj_btn_chagge.png",changeFunc)
    self.changeBtn:setAnchorPoint(ccp(0.5, 0.5))
    -- self:updateUI()
end

function acCzzjTab1:refreshChooseReward()
    local acVo = acCzzjVoApi:getAcVo()
    local reward = FormatItem(acVo.pool2,nil,true)[acVo.cid]
    print_r(reward)
    if reward.type == "se2" then
        reward.iconbg = ""
    end
    if self.midBoxSp then
        self.midBoxSp:removeFromParentAndCleanup(true)
    end
    local bigRewardIcon = G_getItemIcon(reward, 150, true, self.layerNum)
    bigRewardIcon:setAnchorPoint(ccp(0.5, 0.5))
    bigRewardIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(bigRewardIcon, 1)
    bigRewardIcon:setPosition(G_VisibleSizeWidth / 2,  G_isIPad(G_SH- 512,G_SH- 612))
    self.midBoxSp = bigRewardIcon
end


function acCzzjTab1:play(reward, callback)
    local actionTime = 0.2
    local acVo = acCzzjVoApi:getAcVo()
    
    for kk, vv in pairs(reward) do
        for k, v in pairs(vv) do
            local obj = FormatItem(v)[1]
            
            if(obj.type == "czzj")then
                local function lbChange()
                    local lbStr = self.chipNumLbs[obj.id]:getString()
                    local lbStrs = Split(lbStr, "/")
                    self.chipNumLbs[obj.id]:setString(tonumber(lbStrs[1]) + obj.num .. "/"..tonumber(lbStrs[2]))
                    
                    local acArr = CCArray:create()
                    local scale1 = CCScaleTo:create(actionTime, 1.5)
                    acArr:addObject(scale1)
                    local scale2 = CCScaleTo:create(actionTime, 1)
                    acArr:addObject(scale2)
                    local seq = CCSequence:create(acArr)
                    self.chipNumLbs[obj.id]:runAction(seq)
                    
                    if(#vv > 2)then
                        for i = 1, 4 do
                            local lbStr = self.chipNumLbs[i]:getString()
                            local lbStrs = Split(lbStr, "/")
                            lbStrs[1] = tonumber(lbStrs[1]) - tonumber(lbStrs[2])
                            lbStrs[2] = tonumber(lbStrs[2]) + acVo.numAdd[i]
                            
                            self.chipNumLbs[i]:setString(tonumber(lbStrs[1]) .. "/"..tonumber(lbStrs[2]))
                        end
                        
                        local acArr = CCArray:create()
                        -- local delay = CCDelayTime:create((actionTime*3)*(kk-1))
                        -- acArr:addObject(delay)
                        local scale1 = CCScaleTo:create(actionTime * 2, 2)
                        acArr:addObject(scale1)
                        local scale2 = CCScaleTo:create(actionTime, 1)
                        acArr:addObject(scale2)
                        local seq = CCSequence:create(acArr)
                        self.midBoxSp:runAction(seq)
                    end
                    
                    if(kk == #reward and callback)then
                        callback()
                    end
                end
                
                local acArr = CCArray:create()
                if(#reward > 1)then
                    local delay = CCDelayTime:create((actionTime * 2) * (kk - 1))
                    acArr:addObject(delay)
                    local scale1 = CCScaleTo:create(actionTime, 1.5)
                    acArr:addObject(scale1)
                    local callFunc = CCCallFunc:create(lbChange)
                    acArr:addObject(callFunc)
                    local scale2 = CCScaleTo:create(actionTime, 1)
                    acArr:addObject(scale2)
                else
                    local delay = CCDelayTime:create((actionTime * 2 * 3) * (kk - 1))
                    acArr:addObject(delay)
                    for i = 1, 3 do
                        local scale1 = CCScaleTo:create(actionTime, 1.5)
                        acArr:addObject(scale1)
                        if(i == 3)then
                            local callFunc = CCCallFunc:create(lbChange)
                            acArr:addObject(callFunc)
                        end
                        local scale2 = CCScaleTo:create(actionTime, 1)
                        acArr:addObject(scale2)
                    end
                end
                local seq = CCSequence:create(acArr)
                self.chipSps[obj.id]:runAction(seq)
            end
        end
    end
end

function acCzzjTab1:mergeReward()
    if(next(self.award))then
        -- print_r(self.award)
        local reward = {}
        local findFlag = false
        for kk, vv in pairs(self.award) do
            findFlag = false
            for k, v in pairs(reward) do
                if(vv.type == v.type and vv.key == v.key)then
                    v.num = v.num + vv.num
                    findFlag = true
                end
            end
            if(findFlag == false)then
                table.insert(reward, vv)
            end
        end
        -- print_r(reward)
        self.award = reward
    end
end

function acCzzjTab1:updateUI()
    local able = acCzzjVoApi:isChooseReward()
    if not able then
        acCzzjVoApi:showSelectRSD(self.layerNum + 5,function(index) 
            self:refreshChooseReward()
        end)
    else
        self:refreshChooseReward()
    end
    self.changeBtn:setVisible(able)

    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    local acVo = acCzzjVoApi:getAcVo()
    
    if(acCzzjVoApi:isFree() == true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
    
    local firstDiscount = 1
    if(acVo.wheel == 0)then
        firstDiscount = acVo.firstDiscount
        self.firstDiscountLb:setVisible(false)
    else
        self.firstDiscountLb:setVisible(false)
    end
    for i = 1, 4 do
        self.chipNumLbs[i]:setString(acVo.s[i] .. "/"..acVo.numNeed[i] * firstDiscount + acVo.numAdd[i] * acVo.wheel)
    end
end

function acCzzjTab1:dispose()
    G_rj("public/acCzzj/acCzzj_bg.png")
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
