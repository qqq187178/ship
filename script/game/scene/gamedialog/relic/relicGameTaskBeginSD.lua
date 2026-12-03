
-- 秘宝 任务派遣小界面
relicGameTaskBeginSD=newSmallDialog:new()

function relicGameTaskBeginSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function relicGameTaskBeginSD:initOtherParams(params)
    if params and params.taskIdx then
        self.taskIdx = params.taskIdx
    end
    if params and params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function relicGameTaskBeginSD:disposeOther()
    
end

function relicGameTaskBeginSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    self.taskVo = relicVoApi:getTaskList(self.taskIdx)
    self.taskCfg = relicVoApi:getTaskCfg(self.taskVo.taskKey)

    local titleBgSp = G_addSp(self.bgLayer, ccp(5,self.dialogHeight-52), "relic_game_titleBg1.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

    local taskNameLb = G_addWrapLb(titleBgSp, ccp(15, G_getH(titleBgSp)/2), getlocal("relic_game_taskName"..self.taskCfg.q), G_getLS(20,16), 300, {anchorCcp=ccp(0, 0.5), childNum=1, lbType="left", lbTypeV="center", fColor=G_weakWarningColor})

    local timeSp = G_addSp(titleBgSp, ccp(400,G_getH(titleBgSp)/2), "newUI_timeIcon.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})

    G_addLb(titleBgSp, ccp(G_getPx(timeSp)+G_getW(timeSp)+5, G_getPy(timeSp)), GetTimeStrForFleetSlot(self.taskCfg.t), G_getLS(20,16), {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorBlue})

    local rwdBgSp = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2,G_getPy(titleBgSp)-G_getH(titleBgSp)-5), "relic_game_contentBg.png", CCRect(0, 86, 524, 2), CCSizeMake(524, 120), {anchorCcp=ccp(0.5,1), childNum=1})

    G_addWrapLb(rwdBgSp, ccp(G_getW(rwdBgSp)/2, G_getH(rwdBgSp)-16.5), getlocal("heroTrial_reward"), G_getLS(20,16), 220, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center"})

    local function clickBoxHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        G_showReward5(self.layerNum+1, CCSizeMake(540, 600), getlocal("relic_game_taskRandRwdTip1"), relicVoApi:getCfg(self.taskCfg.rp), getlocal("ac_zbjlds_rewardDisplay"), 4)
    end
    local boxSp = G_addSp(rwdBgSp, ccp(75, 45), "relic_game_taskBox"..self.taskCfg.q..".png", {layerNum=self.layerNum, touchNum=7, callFun=clickBoxHandler, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.8})
    G_addSp(boxSp, ccp(G_getW(boxSp)-40, 60), "relic_game_fangdajing.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local lineSp = G_addSp(rwdBgSp, ccp(150, G_getPy(boxSp)), "relic_game_rwdLine.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    
    local iconW = 80
    local posXTb = G_getIconSequencePosx(1,iconW+20,G_getPx(lineSp)+25,3)
    local fixRwdTb = FormatItem(self.taskCfg.r, nil, true)
    for k, v in pairs(fixRwdTb) do
        G_addItem(rwdBgSp, self.layerNum, ccp(posXTb[k], G_getPy(boxSp)), iconW, v, {isShowNum=true,anchorCcp=ccp(0,0.5),childNum=3,touchNum=7})
    end

    local limitHeroKey = relicVoApi:getTaskLimitHero(self.taskVo.idx)
    local needHeroNum = relicVoApi:getTaskNeedHeroNum(self.taskVo.idx)
    local selectHeroVoTb = {}

    local function checkHeroIsSelect(hid)
        for k, v in pairs(selectHeroVoTb) do
            if G_checkIsSameString(v.hid, hid) == true then
                return true
            end
        end
        return false
    end

    local function removeHeroSelect(hid)
        for k, v in pairs(selectHeroVoTb) do
            if G_checkIsSameString(v.hid, hid) == true then
                table.remove(selectHeroVoTb, k)
                do return end
            end
        end
    end

    local refreshNeedFunc = nil
    local refreshHeroSelectContent = nil

    local function initHeroSelectContent()

        local heroSelectLayer = tolua.cast(self.bgLayer:getChildByTag(777), "CCLayer")
        if heroSelectLayer then
            heroSelectLayer:removeFromParentAndCleanup(true)
            heroSelectLayer = nil
        end

        heroSelectLayer = CCLayer:create()
        heroSelectLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
        heroSelectLayer:setPosition(0,0)
        heroSelectLayer:setTag(777)
        self.bgLayer:addChild(heroSelectLayer, 1)

        local heroBgSp = G_addScale9Sp(heroSelectLayer, ccp(self.dialogWidth/2,G_getPy(rwdBgSp)-G_getH(rwdBgSp)-5), "relic_game_contentBg.png", CCRect(0, 86, 524, 2), CCSizeMake(524, 215), {anchorCcp=ccp(0.5,1), childNum=1})

        G_addWrapLb(heroBgSp, ccp(G_getW(heroBgSp)/2, G_getH(heroBgSp)-16.5), getlocal("relic_game_selectHero"), G_getLS(20,16), 220, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center"})

        local posXTb = G_getIconSequencePosx(2,(G_getW(heroBgSp)-80)/needHeroNum,G_getW(heroBgSp)/2,needHeroNum)
        for i = 1, needHeroNum, 1 do
            local heroVo = selectHeroVoTb[i]
            if heroVo == nil then
                G_addSp(heroBgSp, ccp(posXTb[i], 90), "relic_game_heroAdd.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
            else
                local heroNode = CCNode:create()
                heroNode:setPosition(posXTb[i], 90)
                heroBgSp:addChild(heroNode, 1)

                local function cancelHeroHander()
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if checkHeroIsSelect(heroVo.hid) == true then
                        removeHeroSelect(heroVo.hid)
                        if refreshHeroSelectContent then
                            refreshHeroSelectContent()
                        end
                        if refreshNeedFunc ~= nil then
                            refreshNeedFunc()
                        end
                        self.listTv:reloadData()
                    end
                end
                local heroBgSp = heroVoApi:getHeroIcon2(heroVo.hid, heroVo.productOrder, heroNode, nil, heroVo, nil, nil, cancelHeroHander)
                heroBgSp:setTouchPriority(-(self.layerNum-1)*20-7)
                heroBgSp:setPosition(0,0)
                heroBgSp:setScale(157/G_getH(heroBgSp))
            end
        end
    end

    refreshHeroSelectContent = initHeroSelectContent

    initHeroSelectContent()

    local listBgPosY = G_getPy(rwdBgSp)-G_getH(rwdBgSp)-5-215-5
    local listBgSp = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2,listBgPosY), "relic_game_contentBg.png", CCRect(0, 86, 524, 2), CCSizeMake(524, listBgPosY-100), {anchorCcp=ccp(0.5,1), childNum=1})

    G_addWrapLb(listBgSp, ccp(G_getW(listBgSp)/2, G_getH(listBgSp)-16.5), getlocal("relic_game_taskRequire"), G_getLS(20,16), 220, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center"})

    local startPosX = 15
    local needNumLbTb = {}

    -- 将领品质要求
    local qualityNeedBgSp = G_addSp(listBgSp, ccp(startPosX, G_getH(listBgSp)-42), "relic_game_titleBg2.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

    local qualityLb = G_addLb(qualityNeedBgSp, ccp(startPosX, G_getH(qualityNeedBgSp)/2), self.taskCfg.s, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

    local qualitySp = G_addSp(qualityNeedBgSp, ccp(G_getPx(qualityLb)+G_getW(qualityLb), G_getPy(qualityLb)), "StarIcon.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1, scale=0.8})

    local heroWordLb = G_addLb(qualityNeedBgSp, ccp(G_getPx(qualitySp)+G_getW(qualitySp)*qualitySp:getScale(), G_getPy(qualitySp)), getlocal("heroTitle"), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

    local needNumLb1 = G_addLb(qualityNeedBgSp, ccp(G_getW(qualityNeedBgSp)-10, G_getPy(qualitySp)), getlocal("ac_redbagback_lb3",{0, needHeroNum}), 20, {anchorCcp=ccp(1,0.5), childNum=1, fColor=G_ColorRedFlower})
    table.insert(needNumLbTb, needNumLb1)

    -- 将领等级要求
    local levelNeedBgSp = G_addSp(listBgSp, ccp(270, G_getH(listBgSp)-42), "relic_game_titleBg2.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

    G_addLb(levelNeedBgSp, ccp(startPosX, G_getH(qualityNeedBgSp)/2), G_LV()..self.taskCfg.lv, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

    local curNum2 = 0
    local needNumLb2 = G_addLb(levelNeedBgSp, ccp(G_getW(levelNeedBgSp)-10, G_getH(levelNeedBgSp)/2), getlocal("ac_redbagback_lb3",{0, needHeroNum}), 20, {anchorCcp=ccp(1,0.5), childNum=1, fColor=G_ColorRedFlower})
    table.insert(needNumLbTb, needNumLb2)

    -- 需求将领类型
    local needHeroType = 1 -- 1=仅指定 2=仅任意 3=指定+任意
    if limitHeroKey == nil then
        needHeroType = 2
    elseif self.taskCfg.rn > 0 then
        needHeroType = 3
    end
    if needHeroType == 1 or needHeroType == 3 then -- 有指定将领
        -- 指定将领
        local heroNeedBgSp = G_addSp(listBgSp, ccp(startPosX, G_getH(listBgSp)-78), "relic_game_titleBg2.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

        local heroIconPic = "relic_game_noHeroPic.png"
        if heroListCfg[limitHeroKey] and heroListCfg[limitHeroKey].heroIcon then
            heroIconPic = heroListCfg[limitHeroKey].heroIcon
        end
        local heroIconSp = G_addSp(heroNeedBgSp, ccp(startPosX, G_getH(heroNeedBgSp)/2), heroIconPic, {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
        heroIconSp:setScale(30/G_getH(heroIconSp))

        local heroNameLb = G_addWrapLb(heroNeedBgSp, ccp(G_getPx(heroIconSp)+G_getW(heroIconSp)*heroIconSp:getScale()+5, G_getH(heroNeedBgSp)/2), heroVoApi:getHeroName(limitHeroKey), G_getLS(20,16), 120, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

        local needNumLb = G_addLb(heroNeedBgSp, ccp(G_getW(heroNeedBgSp)-10, G_getH(heroNeedBgSp)/2), getlocal("ac_redbagback_lb3",{0, 1}), 20, {anchorCcp=ccp(1,0.5), childNum=1, fColor=G_ColorRedFlower})
        table.insert(needNumLbTb, needNumLb)
    end

    -- 任意将领
    if needHeroType == 2 or needHeroType == 3 then -- 有任意将领
        local tmpPosX = needHeroType == 2 and startPosX or 270
        local anyNeedBgSp = G_addSp(listBgSp, ccp(tmpPosX, G_getH(listBgSp)-78), "relic_game_titleBg2.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

        G_addLb(anyNeedBgSp, ccp(startPosX, G_getH(anyNeedBgSp)/2), getlocal("relic_game_anyHero"), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

        local needNumLb = G_addLb(anyNeedBgSp, ccp(G_getW(anyNeedBgSp)-10, G_getH(anyNeedBgSp)/2), getlocal("ac_redbagback_lb3",{0, self.taskCfg.rn}), 20, {anchorCcp=ccp(1,0.5), childNum=1, fColor=G_ColorRedFlower})
        table.insert(needNumLbTb, needNumLb)
    end

    local needIsOk = false
    -- 刷新需求是否满足
    local function refreshNeedHandler()
        local needFlagTb = {}
        for k,v in pairs(needNumLbTb) do
            needFlagTb[k] = false 
        end

        -- 将领品质
        local qualityOkNum = 0
        for k, v in pairs(selectHeroVoTb) do
            if v.productOrder >= self.taskCfg.s then
                qualityOkNum = qualityOkNum + 1
            end
        end
        if G_isNull(needNumLbTb[1]) == false then
            needNumLbTb[1]:setString(getlocal("ac_redbagback_lb3",{qualityOkNum, needHeroNum}))
            if qualityOkNum >= needHeroNum then
                needFlagTb[1] = true
                needNumLbTb[1]:setColor(G_ColorEquipGreen)
            else
                needFlagTb[1] = false
                needNumLbTb[1]:setColor(G_ColorRedFlower)
            end
        end

        -- 将领等级
        local levelOkNum = 0
        for k, v in pairs(selectHeroVoTb) do
            if v.level >= self.taskCfg.lv then
                levelOkNum = levelOkNum + 1
            end
        end
        if G_isNull(needNumLbTb[2]) == false then
            needNumLbTb[2]:setString(getlocal("ac_redbagback_lb3",{levelOkNum, needHeroNum}))
            if levelOkNum >= needHeroNum then
                needFlagTb[2] = true
                needNumLbTb[2]:setColor(G_ColorEquipGreen)
            else
                needFlagTb[2] = false
                needNumLbTb[2]:setColor(G_ColorRedFlower)
            end
        end

        -- 指定将领
        if needHeroType == 1 or needHeroType == 3 then
            local findFlag = false
            for k, v in pairs(selectHeroVoTb) do
                if G_checkIsSameString(v.hid, limitHeroKey) == true then
                    findFlag = true
                    do break end
                end
            end
            if findFlag == true then
                if G_isNull(needNumLbTb[3]) == false then
                    needNumLbTb[3]:setString(getlocal("ac_redbagback_lb3",{1, 1}))
                    needFlagTb[3] = true
                    needNumLbTb[3]:setColor(G_ColorEquipGreen)
                end
            else
                if G_isNull(needNumLbTb[3]) == false then
                    needNumLbTb[3]:setString(getlocal("ac_redbagback_lb3",{0, 1}))
                    needFlagTb[3] = false
                    needNumLbTb[3]:setColor(G_ColorRedFlower)
                end
            end
        end

        -- 任意将领
        if needHeroType == 2 then
            local tmpHeroNum = 0
            for k, v in pairs(selectHeroVoTb) do
                tmpHeroNum = tmpHeroNum + 1
            end
            if tmpHeroNum >= self.taskCfg.rn then
                needNumLbTb[3]:setString(getlocal("ac_redbagback_lb3",{tmpHeroNum, self.taskCfg.rn}))
                needFlagTb[3] = true
                needNumLbTb[3]:setColor(G_ColorEquipGreen)
            else
                needNumLbTb[3]:setString(getlocal("ac_redbagback_lb3",{tmpHeroNum, self.taskCfg.rn}))
                needFlagTb[3] = false
                needNumLbTb[3]:setColor(G_ColorRedFlower)
            end
        elseif needHeroType == 3 then
            local tmpHeroNum = 0
            for k, v in pairs(selectHeroVoTb) do
                if G_checkIsSameString(v.hid, limitHeroKey) == true then
                else
                    tmpHeroNum = tmpHeroNum + 1
                end
            end
            if tmpHeroNum >= self.taskCfg.rn then
                needNumLbTb[4]:setString(getlocal("ac_redbagback_lb3",{tmpHeroNum, self.taskCfg.rn}))
                needFlagTb[4] = true
                needNumLbTb[4]:setColor(G_ColorEquipGreen)
            else
                needNumLbTb[4]:setString(getlocal("ac_redbagback_lb3",{tmpHeroNum, self.taskCfg.rn}))
                needFlagTb[4] = false
                needNumLbTb[4]:setColor(G_ColorRedFlower)
            end
        end

        needIsOk = true
        for k,v in pairs(needFlagTb) do
            if v == false then
                needIsOk = false
                do return end
            end
        end
    end

    refreshNeedFunc = refreshNeedHandler

    local tvBgPosY = G_getPy(qualityNeedBgSp)-42-G_getH(levelNeedBgSp)-5
    local tvBgSp = G_addScale9Sp(listBgSp, ccp(G_getW(listBgSp)/2,tvBgPosY), "relic_game_heroListBg.png", CCRect(49, 49, 2, 2), CCSizeMake(G_getW(listBgSp)-15, tvBgPosY-10), {anchorCcp=ccp(0.5,1), childNum=1})
    
    local cellWidth = G_getW(tvBgSp)
    local cellHeight = 120
    local heroList = relicVoApi:getCanUseHeroList(self.taskCfg.s, self.taskCfg.lv)
    local rowNum = 5
    local tvNum = math.ceil(#heroList / 5)
    local posXTb = G_getIconSequencePosx(2,100,cellWidth/2,rowNum)
    self.heroNodeTb = {}

    local function refreshHeroSelect(heroIdx)
        local heroNode = self.heroNodeTb[heroIdx]
        local heroVo = heroList[heroIdx]
        if G_isNull(heroNode) == false and heroVo then
            -- G_showLoginLoading()
            local isSelect = checkHeroIsSelect(heroVo.hid)
            if isSelect == true then
                isSelect = false
                removeHeroSelect(heroVo.hid)
            else
                if #selectHeroVoTb >= needHeroNum then
                    G_showTipsDialog(getlocal("relic_game_taskPrompt11",{needHeroNum}))
                    do return end
                end
                isSelect = true
                table.insert(selectHeroVoTb, heroVo)
            end
            local selectBgSp = tolua.cast(heroNode:getChildByTag(111), "CCSprite")
            if selectBgSp then
                selectBgSp:setVisible(isSelect)
            end
            local checkSp = tolua.cast(heroNode:getChildByTag(222), "CCSprite")
            if checkSp then
                checkSp:setVisible(isSelect)
            end
            if refreshHeroSelectContent then
                refreshHeroSelectContent()
            end
            refreshNeedHandler()
            -- G_cancleLoginLoading()
        end
    end

    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local function clickHeroHandler(p1, p2, tag)
                if self and self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    refreshHeroSelect(tag - 100)
                end
            end

            for i = 1, rowNum, 1 do
                local cellIdx = (idx * rowNum) + i
                local heroVo = heroList[cellIdx]
                if heroVo then

                    local heroNode = CCNode:create()
                    heroNode:setPosition(posXTb[i], cellHeight/2)
                    cell:addChild(heroNode)
                    self.heroNodeTb[cellIdx] = heroNode
                    
                    local heroBgSp = heroVoApi:getHeroIcon2(heroVo.hid, heroVo.productOrder, heroNode, nil, heroVo, nil, nil, clickHeroHandler)
                    heroBgSp:setAnchorPoint(ccp(0.5,0.5))
                    heroBgSp:setPosition(0,0)
                    heroBgSp:setScale((cellHeight-10)/G_getH(heroBgSp))
                    heroBgSp:setTag(100+cellIdx)
                    heroBgSp:setTouchPriority(-(self.layerNum-1)*20-3)

                    local selectBgSp = G_addSp(heroNode, ccp(0, 0), "relic_game_heroSelectBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, tag=111, scale=heroBgSp:getScale()})
                    selectBgSp:setVisible(checkHeroIsSelect(heroVo.hid))

                    local checkSp = G_addSp(heroNode, ccp(0, 0), "newUI_checkFlag_2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3, tag=222})
                    checkSp:setVisible(checkHeroIsSelect(heroVo.hid))
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(tvBgSp),G_getH(tvBgSp)-20),nil)
    self.listTv:setPosition(0,10)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.listTv:setMaxDisToBottomOrTop(50)
    tvBgSp:addChild(self.listTv)

    if #heroList < 1 then
        G_addWrapLb(tvBgSp, ccp(G_getW(tvBgSp)/2, G_getH(tvBgSp)/2), getlocal("relic_game_noCanUseHero"), 20, 400, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=G_ColorRedFlower, isBold=true, lbType="center", lbTypeV="center"})
    end

    local function btnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            local tmpHeroTb = relicVoApi:taskAutoSelectHero(self.taskVo.idx)
            if #tmpHeroTb < 1 then
                G_showTipsDialog(getlocal("relic_game_taskPrompt10"))
                do return end
            end
            selectHeroVoTb = tmpHeroTb
            if refreshHeroSelectContent then
                refreshHeroSelectContent()
            end
            refreshNeedHandler()
            self.listTv:reloadData()
        elseif tag == 12 then
            if relicVoApi:getTaskTimes() < 1 then
                G_showTipsDialog(getlocal("relic_game_taskPrompt7"))
                do return end
            end
            if needIsOk == false then
                G_showTipsDialog(getlocal("relic_game_taskPrompt4"))
                do return end
            end
            local function rCallBack()
                if self.operateCallBack then
                    self.operateCallBack()
                end
                self:close()
            end
            local hids = {}
            for k, v in pairs(selectHeroVoTb) do
                table.insert(hids, v.hid)
            end
            relicVoApi:requestTaskBegin(rCallBack, self.taskVo.idx, hids)
        end
    end

    -- 自动选择
    local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0,0), getlocal("mecha_control_autoSelect"), "newUI_btn4.png","newUI_btn4.png", btnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=7,})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(self.dialogWidth/2-100, 50)
    btnItem1:setTag(11)

    -- 派遣
    local btnItem2 = GetButtonItem6("newUI_btn5.png",btnHandler,getlocal("spy_dispatch"),G_getLS(20,16))
    btnMenu:addChild(btnItem2)
    btnItem2:setAnchorPoint(ccp(0.5,0.5))
    btnItem2:setPosition(self.dialogWidth/2+100, G_getPy(btnItem1))
    btnItem2:setTag(12)

    local cur, max = relicVoApi:getTaskTimes()
    G_addLb(btnItem2, ccp(G_getW(btnItem2)/2, G_getH(btnItem2)), getlocal("relic_game_taskTimes")..getlocal("ac_redbagback_lb3",{cur, max}), 20, {anchorCcp=ccp(0.5, 0), childNum=1, fColor= cur < 1 and G_ColorRedFlower or G_ColorWhite})

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(listBgSp), G_getPy(listBgSp)-G_getH(listBgSp)}, 5}
end



