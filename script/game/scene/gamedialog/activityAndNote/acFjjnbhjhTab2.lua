acFjjnbhjhTab2 = commonDialog:new()

function acFjjnbhjhTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.EqupMaxNum = 8
    self.lbTb = {}
    self.spTb = {}
    self.colorTb = {G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple,G_ColorEquipOrange}
    return nc
end

function acFjjnbhjhTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self.posY = G_VisibleSizeHeight - 160
    self:initShenHe()
    self:initInfo()
    self:initTableView()
    self:initBtns()
    self:refresh()
    return self.bgLayer
end

function acFjjnbhjhTab2:initInfo()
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
    
    local desLabel = G_LabelTableView(CCSizeMake(titleW - 20, 50 + addH), getlocal("activity_fjjnbhjh_desc_tab2"), 22, kCCTextAlignmentLeft)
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

function acFjjnbhjhTab2:addEquip(idTb, spTb)
    --添加选中的装备
    for k2, v2 in pairs(idTb) do
        local selectSp = spTb[k2]
        
        --添加选中装备
        local seId = idTb[k2]
        local item = {}
        item.pl = {}
        item.pl[seId] = 1
        local icon, iconScale
        icon, iconScale = G_getItemIcon(FormatItem(item)[1], 80, true, self.layerNum, function()end)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setTag(1991)
        icon:setPosition(selectSp:getContentSize().width * 0.5, selectSp:getContentSize().height * 0.5)
        selectSp:addChild(icon)
        
        -- local cfg = {}
        -- local levelNum = 0
        -- local colorNum = 1
        -- if superEquipListCfg and superEquipListCfg.equipListCfg[seId] then
        --     cfg = superEquipListCfg.equipListCfg[seId]
        --     levelNum = cfg.lv
        --     colorNum = cfg.color
        -- end
        
        -- if levelNum > 0 then
        --     local numLabel = GetTTFLabel("lv."..levelNum, 50)
        --     numLabel:setAnchorPoint(ccp(1, 0))
        --     numLabel:setPosition(icon:getContentSize().width - 10, 10)
        --     numLabel:setColor(self.colorTb[colorNum - 1])
        --     icon:addChild(numLabel, 1)
        -- end
        
        selectSp:getChildByTag(77):setVisible(true)
        selectSp.seId = seId
    end
    
    self:refresh()
end

function acFjjnbhjhTab2:getCurIds()
    local idTb = {}
    for k, v in pairs(self.spTb) do
        if v:getChildByTag(1991) ~= nil then
            table.insert(idTb, v.seId)
        end
    end
    return idTb
end

function acFjjnbhjhTab2:updateUI()
    local acVo = acFjjnbhjhVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        end
        self:refresh()
    end
end

function acFjjnbhjhTab2:initTableView()
    local addH_lb = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        addH_lb = 50
    end
    
  for i=1,4 do
        local posY = self.posY + addH_lb - 30 * i - 5
    local icons=CCSprite:createWithSpriteFrameName("wawa_big_icon"..i..".png")
            icons:setAnchorPoint(ccp(0, 0))
            icons:setPosition(ccp(30, posY))
            self.bgLayer:addChild(icons)
        
        local lb = GetTTFLabel(getlocal("activity_fjjnbhjh_tab2_lb1", {0}), 25)
        lb:setAnchorPoint(ccp(0, 0))
        lb:setPosition(ccp(60, posY))
        lb:setColor(self.colorTb[i])
        self.bgLayer:addChild(lb)
        self.lbTb[i] = lb
    end
    
    local bkg1 = CCSprite:createWithSpriteFrameName("wawa_tab2_bkg3.png")
    bkg1:setAnchorPoint(ccp(0.5, 0.5))
    bkg1:setPosition(ccp(G_VisibleSizeWidth * 0.5, self.posY - 300))
    bkg1:setOpacity(0)
    self.bgLayer:addChild(bkg1)
    self.bkg1 = bkg1
    
    local bkg2 = CCSprite:createWithSpriteFrameName("wawa_tab2_bkg2.png")
    bkg2:setAnchorPoint(ccp(0.5, 0.5))
    bkg2:setPosition(ccp(bkg1:getContentSize().width * 0.5, bkg1:getContentSize().height * 0.5))
    self.bkg1:addChild(bkg2)
    self.bkg2 = bkg2
    
    local bkg3 = CCSprite:createWithSpriteFrameName("wawa_tab2_bkg1.png")
    bkg3:setAnchorPoint(ccp(0.5, 0.5))
    bkg3:setPosition(ccp(bkg2:getPositionX(), bkg2:getPositionY()))
    self.bkg1:addChild(bkg3)
    self.bkg3 = bkg3
    
    local bkg4 = CCSprite:createWithSpriteFrameName("wawa_tab2_bkg3.png")
    bkg4:setAnchorPoint(ccp(0.5, 0.5))
    bkg4:setPosition(ccp(bkg2:getPositionX(), bkg2:getPositionY()))
    self.bkg1:addChild(bkg4)
    
    local function clkItem(object, name, tag)
        local curSp = self.spTb[tag]
        local showEqList = {}
        --选择添加装备
        if curSp:getChildByTag(1991) == nil then
            --查看空位置数量
            local nilSpTb = {curSp}
            for k, v in pairs(self.spTb) do
                if k ~= tag then
                    if v:getChildByTag(1991) == nil then
                        table.insert(nilSpTb, v)
                    else
                        table.insert(showEqList, v.seId)
                    end
                end
            end

            local function callBack(idTb)
                self:addEquip(idTb, nilSpTb)
            end
            acFjjnbhjhSelectDialog:showSelectEquipDialog(SizeOfTable(nilSpTb), self.layerNum + 1, callBack, showEqList)
        else
            --移除当前装备
            local sp = curSp:getChildByTag(1991)
            sp:removeFromParentAndCleanup(true)
            sp = nil
            
            curSp:getChildByTag(77):setVisible(false)
            -- 显示小加号
            local addSp = tolua.cast(self.bkg1:getChildByTag(10 + tag), "CCSprite")
            addSp:setVisible(false)
        end
        self:refresh()
    end
    
    for i = 1, 8 do
        local lineSp = CCSprite:createWithSpriteFrameName("wawa_tab2_line.png")
        lineSp:setAnchorPoint(ccp(1, 0))
        lineSp:setPosition(ccp(bkg2:getPositionX(), bkg2:getPositionY()))
        lineSp:setRotation(45 * i)
        lineSp:setTag(10 + i)
        lineSp:setVisible(false)
        bkg1:addChild(lineSp)
        -- 忽隐忽现
        local fade1 = CCFadeTo:create(1, 55)
        local fade2 = CCFadeTo:create(1, 255)
        local seq = CCSequence:createWithTwoActions(fade1, fade2)
        local repeatEver = CCRepeatForever:create(seq)
        lineSp:runAction(repeatEver)
        
        local sp = LuaCCSprite:createWithSpriteFrameName("wawa_tab2_item_bkg.png", clkItem)
        sp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        sp:setAnchorPoint(ccp(0.5, 0.5))
        sp:setTag(i)
        bkg1:addChild(sp, 2)
        self.spTb[i] = sp
        local lineX = lineSp:getPositionX()
        local lineY = lineSp:getPositionY()
        if i == 1 then
            lineSp:setPosition(ccp(lineX, lineY - 5))
            sp:setPosition(bkg1:getContentSize().width * 0.5, bkg1:getContentSize().height - 55)
        elseif i == 2 then
            lineSp:setPosition(ccp(lineX - 1, lineY - 8))
            sp:setPosition(bkg1:getContentSize().width * 0.75, bkg1:getContentSize().height * 0.75)
        elseif i == 3 then
            lineSp:setPosition(ccp(lineX - 2, lineY - 5))
            sp:setPosition(bkg1:getContentSize().width - 55, bkg1:getContentSize().height * 0.5)
        elseif i == 4 then
            lineSp:setPosition(ccp(lineX, lineY - 2))
            sp:setPosition(bkg1:getContentSize().width * 0.75, bkg1:getContentSize().height * 0.25)
        elseif i == 5 then
            lineSp:setPosition(ccp(lineX, lineY - 4))
            sp:setPosition(bkg1:getContentSize().width * 0.5, 55)
        elseif i == 6 then
            lineSp:setPosition(ccp(lineX - 5, lineY + 5))
            sp:setPosition(bkg1:getContentSize().width * 0.25, bkg1:getContentSize().height * 0.25)
        elseif i == 7 then
            lineSp:setPosition(ccp(lineX + 1, lineY + 5))
            sp:setPosition(55, bkg1:getContentSize().height * 0.5)
        elseif i == 8 then
            lineSp:setPosition(ccp(lineX, lineY - 3))
            sp:setPosition(bkg1:getContentSize().width * 0.25, bkg1:getContentSize().height * 0.75)
        end
        
        local addSp = CCSprite:createWithSpriteFrameName("wawa_tab2_plus.png")
        addSp:setPosition(ccp(sp:getContentSize().width / 2, sp:getContentSize().height / 2))
        sp:addChild(addSp)
        
        local addSp2 = CCSprite:createWithSpriteFrameName("wawa_big_closeBtn.png")
        addSp2:setAnchorPoint(ccp(1, 1))
        addSp2:setTag(77)
        addSp2:setVisible(false)
        addSp2:setPosition(ccp(sp:getContentSize().width + 5, sp:getContentSize().height + 5))
        sp:addChild(addSp2, 3)
    end
end

function acFjjnbhjhTab2:removeAll()
    for k, v in pairs(self.spTb) do
        if v:getChildByTag(1991) ~= nil then
            --移除当前装备
            local sp = v:getChildByTag(1991)
            sp:removeFromParentAndCleanup(true)
            sp = nil
            
            v:getChildByTag(77):setVisible(false)
            
            local addSp = tolua.cast(self.bkg1:getChildByTag(10 + k), "CCSprite")
            addSp:setVisible(false)
        end
    end
    self:refresh()
end

function acFjjnbhjhTab2:initBtns()
    local function cleanHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        self:removeAll()
    end
    local cleanBtn = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall.png", cleanHandler, nil, getlocal("activity_fjjnbhjh_tab2_btn1"), 25, 11)
    cleanBtn:setAnchorPoint(ccp(0.5, 0))
    local cleanMenu = CCMenu:createWithItem(cleanBtn)
    cleanMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    cleanMenu:setPosition(ccp(G_VisibleSizeWidth / 2 - 200, 35))
    self.bgLayer:addChild(cleanMenu)
    self.cleanBtn = cleanBtn
    
    local function autuAddHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        --查看空位置数量
        local nilSpList = {}
        for k, v in pairs(self.spTb) do
            local itemSp = v:getChildByTag(1991)
            if itemSp == nil then
                table.insert(nilSpList, v)
            end
        end
        local addNum = SizeOfTable(nilSpList)
        --添加选中的装备
        local eqTb = {}
        for i = 2, 5 do
            local allEqTb = acFjjnbhjhVoApi:getFenJieList(i)

            local showEqList = {}
            for k, v in pairs(self.spTb) do
                if v:getChildByTag(1991) ~= nil then
                    table.insert(showEqList, v.seId)
                end
            end
            for k, v in pairs(showEqList) do
                for k2, v2 in pairs(allEqTb) do
                    if v == v2.sid then
                        print(v, v2.sid)
                        if v2.num > 1 then
                            v2.num = v2.num - 1
                        else
                            table.remove(allEqTb, k2)
                        end
                        do break end
                    end
                end
            end
            
            for k, v in pairs(allEqTb) do
                if SizeOfTable(eqTb) >= addNum then
                    do break end
                end
                for j = 1, v.num do
                    if SizeOfTable(eqTb) >= addNum then
                        do break end
                    end
                    table.insert(eqTb, v)
                end
            end
        end
        
        local function sortFunc(a, b)
            if a and b and a.sid and b.sid then
                return a.sid < b.sid
            end
        end
        table.sort(eqTb, sortFunc)
        
        local idTb = {}
        for k2, v2 in pairs(eqTb) do
            idTb[k2] = v2.sid
        end
        
        self:addEquip(idTb, nilSpList)
    end
    local autuAddBtn = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall.png", autuAddHandler, nil, getlocal("activity_fjjnbhjh_tab2_btn2"), 25, 11)
    autuAddBtn:setAnchorPoint(ccp(0.5, 0))
    local autuAddMenu = CCMenu:createWithItem(autuAddBtn)
    autuAddMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    autuAddMenu:setPosition(ccp(G_VisibleSizeWidth / 2, 35))
    self.bgLayer:addChild(autuAddMenu)
    self.autuAddBtn = autuAddBtn
    
    local function fenJieHandler()
        local function callFun2()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function callback(fn, data)
                self:addForbidLayer()
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data then
                    print_r(sData,"fjjnbhjh_decompose")
                    planeVoApi:initData(sData)
                    self.fjData = sData
                    self:showEffs()
                else
                    self:removeForbidLayer()
                end
            end
            socketHelper:fjjnbhjh_decompose(self:getCurIds(), callback)
        end
        local function callFun()
            if self:hasTipsItem() == true then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), callFun2, getlocal("dialog_title_prompt"), getlocal("activity_fjjnbhjh_tab2_tips2"), nil, self.layerNum + 1, nil, nil, nil, getlocal("confirm"), getlocal("cancel"))
            else
                callFun2()
            end
        end
        
        local size = SizeOfTable(self:getCurIds())
        if size > 0 then
            callFun()
        else
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_fjjnbhjh_tab2_tips1"), 30)
        end
    end
    local fenJieBtn = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", fenJieHandler, nil, getlocal("activity_fjjnbhjh_tab2_btn3"), 25, 11)
    fenJieBtn:setAnchorPoint(ccp(0.5, 0))
    local fenJieMenu = CCMenu:createWithItem(fenJieBtn)
    fenJieMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    fenJieMenu:setPosition(ccp(G_VisibleSizeWidth / 2 + 200, 35))
    self.bgLayer:addChild(fenJieMenu)
    
    local wsize = 25
    if G_isLongLanguage() then
        wsize = 20
    end
    local tipsLb = GetTTFLabel(getlocal("activity_fjjnbhjh_tab2_tips"), wsize)
    tipsLb:setAnchorPoint(ccp(0.5, 0))
    tipsLb:setPosition(ccp(G_VisibleSizeWidth * 0.5, 120))
    tipsLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(tipsLb)
    self.fenJieBtn = fenJieBtn
end

function acFjjnbhjhTab2:fenJieHandler()
    local sData = self.fjData
    local award = {}
    --特殊奖励
    if sData.data.extraReward then
        local reward1 = FormatItem(sData.data.extraReward, true)[1]
        table.insert(award, reward1)
        G_addPlayerAward(reward1.type, reward1.key, reward1.id, reward1.num, nil, true)
    end
    --普通奖励
    for k, v in pairs(sData.data.reward) do
        local reward = FormatItem(v, true)[1]
        table.insert(award, reward)
        G_addPlayerAward(reward.type, reward.key, reward.id, reward.num, nil, true)
    end
    G_showRewardTip(award, true)
    
    -- superEquipVoApi:initData(sData.sequip)
    self:removeAll()
    self:removeForbidLayer()
end

function acFjjnbhjhTab2:showEffs()
    self.cleanBtn:setEnabled(false)
    self.autuAddBtn:setEnabled(false)
    self.fenJieBtn:setEnabled(false)
    local totalT = 2
    
    local function fenjieFun()
        self:fenJieHandler()
    end
    local acCallFunc = CCCallFunc:create(fenjieFun)
    local rotate1 = CCRotateBy:create(totalT, 360)
    local reverseBy1 = rotate1:reverse()
    
    local acArr1 = CCArray:create()
    acArr1:addObject(rotate1)
    local seq1 = CCSequence:create(acArr1)
    self.bkg2:runAction(seq1)
    
    local acArr2 = CCArray:create()
    acArr2:addObject(reverseBy1)
    acArr2:addObject(acCallFunc)
    local seq2 = CCSequence:create(acArr2)
    self.bkg3:runAction(seq2)
    
    for k, v in pairs(self.spTb) do
        local itemSp = v:getChildByTag(1991)
        if itemSp then
            v:getChildByTag(77):setVisible(false)
            local pos = ccp(self.bkg1:getPositionX(), self.bkg1:getPositionY())
            local localPos = v:convertToNodeSpace(pos)
            local moveTo = CCMoveTo:create(totalT * 0.5, localPos)
            local scaleToSmall = CCScaleTo:create(totalT * 0.5, 0)
            local acArr = CCArray:create()
            acArr:addObject(moveTo)
            acArr:addObject(scaleToSmall)
            local seq = CCSequence:create(acArr)
            itemSp:runAction(seq)
        end
    end
    
    local acDelay = CCDelayTime:create(totalT * 0.5)
    local scaleToBig = CCScaleTo:create(totalT * 0.5, 6)
    local acArr_cl = CCArray:create()
    acArr_cl:addObject(acDelay)
    acArr_cl:addObject(scaleToBig)
    local seq_cl = CCSequence:create(acArr_cl)
    self.starParticleS:runAction(seq_cl)
end

function acFjjnbhjhTab2:refresh()
    local vo = acFjjnbhjhVoApi:getAcVo()
    local idTb = self:getCurIds()
    print("refresh:", G_dayin(idTb))
    local sourceNum = acFjjnbhjhVoApi:getScoure(idTb)
    
    local particleName = "public/superEquip/superEquipGetwhite.plist"
    if sourceNum < vo.colorScoureTb[1] then
        particleName = "public/superEquip/superEquipGetwhite.plist"
    elseif sourceNum < vo.colorScoureTb[2] then
        particleName = "public/superEquip/superEquipGetgreen.plist"
    elseif sourceNum < vo.colorScoureTb[3] then
        particleName = "public/superEquip/superEquipGetblue.plist"
    elseif sourceNum < vo.colorScoureTb[4] then
        particleName = "public/superEquip/superEquipGetpurple.plist"
    else
        particleName = "public/superEquip/superEquipGetyellow.plist"
    end
    
    if self.starParticleS then
        self.starParticleS:removeFromParentAndCleanup(true)
        self.starParticleS = nil
    end
    local starParticleS = CCParticleSystemQuad:create(particleName)
    starParticleS:setAnchorPoint(ccp(0.5, 0.5))
    starParticleS:setPosition(self.bkg1:getContentSize().width * 0.5, self.bkg1:getContentSize().height * 0.5)
    self.bkg1:addChild(starParticleS, 5)
    self.starParticleS = starParticleS
    
    for k, v in pairs(self.spTb) do
        local addSp = tolua.cast(self.bkg1:getChildByTag(10 + k), "CCSprite")
        if v and self.spTb[k + 1] and v:getChildByTag(1991) and self.spTb[k + 1]:getChildByTag(1991) then
            addSp:setVisible(true)
        else
            addSp:setVisible(false)
        end
        if k == 8 then
            if v and self.spTb[1] and v:getChildByTag(1991) and self.spTb[1]:getChildByTag(1991) then
                addSp:setVisible(true)
            else
                addSp:setVisible(false)
            end
        end
    end
    
  for i=1,4 do
        local eqNum = 0
        local numTb = acFjjnbhjhVoApi:getFenJieList(i+1)
        for k, v in pairs(numTb) do
            eqNum = eqNum + v.num
        end
        self.lbTb[i]:setString(getlocal("activity_fjjnbhjh_tab2_lb1", {eqNum}))
    end
    
    self.cleanBtn:setEnabled(true)
    self.autuAddBtn:setEnabled(true)
    self.fenJieBtn:setEnabled(true)
end

function acFjjnbhjhTab2:hasTipsItem()
    local ids = self:getCurIds()
    for k, v in pairs(ids) do
        if planeGrowCfg and planeGrowCfg.grow[v].color > 3 then
            return true
        end
    end
    return false
end

function acFjjnbhjhTab2:initShenHe()
    if base.harmonyversion == 1 then
        self.tabStr = {"", getlocal("sh_activity_fjjnbhjh_tab2_info4"), "\n", getlocal("sh_activity_fjjnbhjh_tab2_info3"), "\n", getlocal("sh_activity_fjjnbhjh_tab2_info2"), "\n", getlocal("sh_activity_fjjnbhjh_tab2_info1")}
    else
        self.tabStr = {"", getlocal("activity_fjjnbhjh_tab2_info3"), "\n", getlocal("activity_fjjnbhjh_tab2_info2"), "\n", getlocal("activity_fjjnbhjh_tab2_info1")}
    end
end

function acFjjnbhjhTab2:stopEffs()
    self.bkg2:stopAllActions()
    self.bkg3:stopAllActions()
    self.starParticleS:stopAllActions()
    for k, v in pairs(self.spTb) do
        local itemSp = v:getChildByTag(1991)
        if itemSp then
            itemSp:stopAllActions()
        end
    end
end

function acFjjnbhjhTab2:addForbidLayer()
    local function touch()
        self:stopEffs()
        self:fenJieHandler()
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

function acFjjnbhjhTab2:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:setPosition(ccp(9999, 0))
    end
end

function acFjjnbhjhTab2:dispose()
    self:stopEffs()
    self:removeAll()
    self.lbTb = {}
    self.spTb = {}
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
