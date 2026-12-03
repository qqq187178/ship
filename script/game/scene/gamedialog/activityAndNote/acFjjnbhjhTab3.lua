acFjjnbhjhTab3 = commonDialog:new()

function acFjjnbhjhTab3:new(gotoTab2Func)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    self.gotoTab2Func = gotoTab2Func
    
    return nc
end

function acFjjnbhjhTab3:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acFjjnbhjhVoApi:getAcVo()
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acFjjnbhjhTab3:initView()
    local acVo = acFjjnbhjhVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acFjjnbhjhVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_fjjnbhjh_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
end

function acFjjnbhjhTab3:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - 290 - 30), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acFjjnbhjhTab3:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        local acVo = acFjjnbhjhVoApi:getAcVo()
        return #acVo.taskList
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 60, 146)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, 128))
        backSprie:setPosition(ccp(0, 128 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        backSprie:setOpacity(0)

        local acVo = acFjjnbhjhVoApi:getAcVo()
        local data = acVo.taskList[idx + 1]
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, 133))
        itemBg:setPosition(0, 0)
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)

        local titileBgData = {m1=3,m2=4,m3=1,m4=2,m5=5}
        local titleBg = LuaCCSprite:createWithSpriteFrameName("acxscz_t".. titileBgData[acVo.taskList[idx+1].type] ..".png",function()end)
        titleBg:setPosition(0, 128)
        titleBg:setAnchorPoint(ccp(0, 1))
        backSprie:addChild(titleBg)
        
        local strDesc = getlocal("activity_fjjnbhjh_"..acVo.taskList[idx+1].type, {acVo.task[idx+1][1], data.num})
        local descLb = GetTTFLabelWrap(strDesc, 20, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        descLb:setPosition(20, 128 - 26+5)
        descLb:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb)
        -- descLb:setColor(ccc3(101, 227, 254))
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(data.serverreward)
        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 60, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(15 + (j - 1) * 70, 42))
            backSprie:addChild(icon)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 18 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 0)
            icon:addChild(numLabel, 1)
        end
        
        local isGet = acVo.task[idx+1][2]
        local btnType = 1 --1前往 2可领取 3已领取
        local btnStr = getlocal("activity_heartOfIron_goto")
        if(acVo.task[idx+1][1] >= data.num and isGet == 0)then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
            btnType = 2
        elseif(isGet == 1)then --已领取
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType == 1)then
                if(acVo.taskList[idx+1].type=="m1" or acVo.taskList[idx+1].type=="m2")then
                    G_goToDialog("pl", self.layerNum + 1, true)
                else
                    self.gotoTab2Func()
                end
            elseif(btnType == 2)then
                local function getRewardCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    print_r(sData, "listBtnCallback")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.fjjnbhjh)
                        local award = {}
                        -- for k, v in pairs(sData.data.fjjnbhjh.reward) do
                        for k, v in pairs(FormatItem(sData.data.fjjnbhjh.reward)) do
                            -- local obj = FormatItem(v)[1]
                            local obj = v
                            table.insert(award, obj)
                            G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                        end
                        G_showRewardTip(award, true)
                        self:updateUI()
                    end
                end
                socketHelper:fjjnbhjh_treward(idx+1, getRewardCallback)
            end
        end
        local btnItem
        if(btnType == 1)then
            btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, " ", G_t8)
        else
            btnItem = GetButtonItem("allianceshare_green.png", "allianceshare_green2.png", "allianceshare_green2.png", listBtnCallback, nil, " ", G_t8)
        end
        btnItem:setScaleX(140 / btnItem:getContentSize().width)
        btnItem:setScaleY(63 / btnItem:getContentSize().height)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(490, 45))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, 25)
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(490, 45)
        backSprie:addChild(btnLabel, 1)
        
        if(btnType == 3)then --已领取
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acFjjnbhjhTab3:updateUI()
    local acVo = acFjjnbhjhVoApi:getAcVo()
    
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    
    -- if(self.plusDescLb)then
    --     self.plusDescLb:setString(getlocal("activity_feedback_vip_plus_desc",{playerVoApi:getVipLevel(),acVo.vip[1],acVo.plus[1]*100,acVo.vip[2],acVo.plus[2]*100}))
    -- end
end

function acFjjnbhjhTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
