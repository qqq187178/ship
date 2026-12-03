
-- 深海秘宝 旋涡探宝主界面 （任务玩法） 
relicGameDialog=commonDialog:new()

function relicGameDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.leftTimeLbTb = {}
    nc.newTaskIdx = nil
    nc.taskStatusOldTb = {}

    G_ap("public/relic/relicImage1")
    G_ap("public/relic/relicPicImage1")
    G_ap("public/relic/relicPicImage2")
    G_ap("public/relic/relicGameImage1")
    return nc
end

function relicGameDialog:dispose()

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/relic/relicImage1")
    G_rp("public/relic/relicPicImage1")
    G_rp("public/relic/relicPicImage2")
    G_rp("public/relic/relicGameImage1")
    G_rj("public/relic/relic_bkg_2.jpg")
end

function relicGameDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)
    if G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    local bkgSp = G_addSp_noPlist(self.bgLayer, "public/relic/relic_bkg_2.jpg", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(35, G_SH-115), 4, "relic_game_info",{touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    local function btnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then -- 购买派遣次数
            local canBuy, leftNum = relicVoApi:checkCanBuyTaskNum()
            if canBuy == false then
                G_showTipsDialog(getlocal("backstage1987"))
                do return end
            end
            local needGems = relicVoApi:getCfg("gt")
            local function buyTimesHandler()
                local function rCallBack()
                    self:refreshTaskTimes()
                    playerVoApi:setGems(playerVoApi:getGems()-needGems)
                end
                relicVoApi:requestTaskBuyLimit(rCallBack, 1)
            end
            local function confirm()
                if needGems > playerVoApi:getGems() then --金币不足
                    GemsNotEnoughDialog(nil,nil,needGems-playerVoApi:getGems(),self.layerNum+2,needGems)
                else
                    buyTimesHandler()
                end
            end
            G_showSureAndCancle2(self.layerNum+1,getlocal("relic_game_taskPrompt2",{needGems,leftNum,relicVoApi:getCfg("gtLimit")}),confirm)
        elseif tag == 12 then -- 一键派遣
            if relicVoApi:getTaskTimes() < 1 then
                G_showTipsDialog(getlocal("relic_game_taskPrompt7"))
                do return end
            end
            if relicVoApi:checkHasCanBeginTask() == false then
                G_showTipsDialog(getlocal("relic_game_taskPrompt8"))
                do return end
            end
            local function rCallBack()
                self:refreshTaskTimes()
                self:refreshTv()
            end
            relicVoApi:taskBeginOneKey(rCallBack)
        end
    end

    -- 购买派遣次数
    local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0,0), nil, "newUI_plusBtn.png","newUI_plusBtn.png", btnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(G_SW-30, G_SH-115)
    btnItem1:setTag(11)

    self.timesLb = G_addLb(self.bgLayer, ccp(G_getPx(btnItem1)-G_getW(btnItem1)/2-10, G_getPy(btnItem1)), "", 20, {anchorCcp=ccp(1, 0.5), childNum=1, fColor=G_ColorEquipGreen})

    self.timesWordLb = G_addLb(self.bgLayer, ccp(G_getPx(self.timesLb)-G_getW(self.timesLb), G_getPy(self.timesLb)), getlocal("relic_game_taskTimes"), 20, {anchorCcp=ccp(1, 0.5), childNum=1})

    -- 一键派遣
    local btnItem2 = GetButtonItem6("newUI_btn4.png",btnHandler,getlocal("relic_game_oneKey"),G_getLS(20,16))
    btnMenu:addChild(btnItem2)
    btnItem2:setAnchorPoint(ccp(0.5,0.5))
    btnItem2:setPosition(G_SW/2, 50)
    btnItem2:setTag(12)

    -- 进度宝箱
    local function clickScheduleBox()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if relicVoApi:getRewardBoxNum() < 1 then
            G_showReward5(self.layerNum+1, CCSizeMake(540, 600), getlocal("relic_game_taskRandRwdTip1"), relicVoApi:getCfg("bp"), getlocal("ac_zbjlds_rewardDisplay"), 4, {bottomDesc=getlocal("relic_game_taskRandRwdTip2"), bottomDescColor=G_weakWarningColor})
            do return end
        end
        local function rCallBack()
            self:refreshRewardBox()
        end
        relicVoApi:requestScheduleReward(rCallBack)
    end
    self.scheduleBoxSp = G_addTouchSprite(self.bgLayer, ccp(65,G_SH-280), "relic_game_scheduleBox.png", {layerNum=self.layerNum, touchNum=6, callFun=clickScheduleBox, anchorCcp=ccp(0.5,0.5), childNum=3})

    self.scheduleBar = AddProgramTimer(self.scheduleBoxSp,ccp(G_getW(self.scheduleBoxSp)/2,10),11,22,"","relic_game_scheduleBar1.png","relic_game_scheduleBar2.png",33,nil,nil,nil,20)

    self:refreshTaskTimes()
    self:refreshRewardBox()

    base:addNeedRefresh(self)
end

function relicGameDialog:refreshTaskTimes()
    if G_isNull(self.timesLb) == false then
        local cur, max = relicVoApi:getTaskTimes()
        self.timesLb:setString(getlocal("ac_redbagback_lb3",{cur, max}))
        
        if G_isNull(self.timesWordLb) == false then
            self.timesWordLb:setPositionX(G_getPx(self.timesLb)-G_getW(self.timesLb))
        end
    end
end

function relicGameDialog:refreshRewardBox()
    if G_isNull(self.scheduleBar) == false then
        local cur, need = relicVoApi:getRewardBoxSchedule(true)
        self.scheduleBar:setPercentage(cur/need*100)
        
        local lb = tolua.cast(self.scheduleBar:getChildByTag(22),"CCLabelTTF")
        if lb then
            lb:setAnchorPoint(ccp(0.5,1))
            lb:setPositionY(0)
            lb:setString(cur.."/"..need)
        end

        local num = relicVoApi:getRewardBoxNum()
        if num > 0 then
            local numBg = tolua.cast(self.scheduleBoxSp:getChildByTag(44),"CCSprite")
            if numBg == nil then
                numBg = G_addSp(self.scheduleBoxSp, ccp(G_getW(self.scheduleBoxSp)-15, G_getH(self.scheduleBoxSp)-20), "relic_game_scheduleBoxNumBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.7, tag=44})
                G_addLb(numBg, getCenterPoint(numBg), num, 16, {anchorCcp=ccp(0.5, 0.5), childNum=1, scale=1/0.7, tag=101})
            else
                local lb = tolua.cast(numBg:getChildByTag(101),"CCLabelTTF")
                if lb then
                    lb:setString(num)
                end
            end
        else
            local numBg = tolua.cast(self.scheduleBoxSp:getChildByTag(44),"CCSprite")
            if numBg then
                numBg:removeFromParentAndCleanup(true)
                numBg = nil
            end
        end
    end
end

function relicGameDialog:initTableView()
    self.cellWidth = G_SW
    self.cellHeight = 170
    self.dataList = relicVoApi:getTaskList() or {}
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tvHeight = G_SH-350-90
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,90)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local touchSp1 = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_getPy(self.tv)+tvHeight), "newUI_bkg6.png", CCRect(11, 11, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0), childNum=1,touchNum=5, layerNum=self.layerNum})
    touchSp1:setVisible(false)

    local touchSp2 = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_getPy(self.tv)), "newUI_bkg6.png", CCRect(11, 11, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,1), childNum=1,touchNum=5, layerNum=self.layerNum})
    touchSp2:setVisible(false)
end

function relicGameDialog:refreshTv(flag)
    self.pauseTick = true
    self.dataList = relicVoApi:getTaskList() or {}
    self.tvNum = SizeOfTable(self.dataList)
    self.taskStatusOldTb = {}
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    if flag == true then
        self.tv:recoverToRecordPoint(recordPoint)
    end
    self.pauseTick = nil
end

function relicGameDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.dataList[cellIdx]
        if cellData then
            
            local taskCfg = relicVoApi:getTaskCfg(cellData.taskKey)

            local cellBgSp = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), "relic_game_taskCell"..taskCfg.q..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

            local bgWidth, bgHeight = G_getW(cellBgSp), G_getH(cellBgSp)

            local taskNameLb = G_addWrapLb(cellBgSp, ccp(15, bgHeight - 17), getlocal("relic_game_taskName"..taskCfg.q), G_getLS(20,16), 300, {anchorCcp=ccp(0, 0.5), childNum=1, lbType="left", lbTypeV="center"})

            local function removeNewHandler()
                self.newTaskIdx = nil
                local newSp = tolua.cast(cellBgSp:getChildByTag(10777),"CCSprite")
                if newSp then
                    newSp:removeFromParentAndCleanup(true)
                    newSp = nil
                end
            end

            local function clickBoxHandler()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    removeNewHandler()
                    G_showReward5(self.layerNum+1, CCSizeMake(540, 600), getlocal("relic_game_taskRandRwdTip1"), relicVoApi:getCfg(taskCfg.rp), getlocal("ac_zbjlds_rewardDisplay"), 4)
                end
            end
            local boxSp = G_addSp(cellBgSp, ccp(85, 65), "relic_game_taskBox"..taskCfg.q..".png", {layerNum=self.layerNum, touchNum=3, callFun=clickBoxHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
            G_addSp(boxSp, ccp(G_getW(boxSp)-40, 60), "relic_game_fangdajing.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

            if self.newTaskIdx == cellData.idx then
                G_addSp(cellBgSp, ccp(2, bgHeight-33), "relic_game_new.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1, scale=1.2, tag=10777})
            end

            local fixRwdTitleBg = G_addSp(cellBgSp, ccp(170, bgHeight-40), "relic_game_fixRwdTitleBg.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

            G_addWrapLb(fixRwdTitleBg, ccp(10, G_getH(fixRwdTitleBg)/2), getlocal("tradeWar_staticReward"), G_getLS(20,16), 200, {anchorCcp=ccp(0, 0.5), childNum=1, lbType="left", lbTypeV="center"})

            local iconW = 70
            local posXTb = G_getIconSequencePosx(1,iconW+10,G_getPx(fixRwdTitleBg),3)
            local fixRwdTb = FormatItem(taskCfg.r, nil, true)
            for k, v in pairs(fixRwdTb) do
                G_addItem(cellBgSp, self.layerNum, ccp(posXTb[k], 50), iconW, v, {isShowNum=true,anchorCcp=ccp(0,0.5),childNum=3})
            end

            local function btnHandler(tag)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                removeNewHandler()
                local status = relicVoApi:getTaskStatus(cellData.idx)
                if tag == 11 then
                    if status == 0 then
                        local needGems = relicVoApi:getCfg("rt")
                        local function refreshHandler()
                            local function rCallBack()
                                self:refreshTv()
                                playerVoApi:setGems(playerVoApi:getGems()-needGems)
                            end
                            self.newTaskIdx = cellData.idx
                            relicVoApi:requestTaskRefresh(rCallBack, cellData.idx)
                        end
                        local function confirm()
                            if needGems > playerVoApi:getGems() then --金币不足
                                GemsNotEnoughDialog(nil,nil,needGems-playerVoApi:getGems(),self.layerNum+2,needGems)
                            else
                                refreshHandler()
                            end
                        end
                        G_showSureAndCancle2(self.layerNum+1,getlocal("relic_game_taskPrompt3",{needGems}),confirm)
                    else
                        G_showTipsDialog(getlocal("relic_game_taskPrompt1"))
                    end
                elseif tag == 12 then
                    if status == 0 then
                        local function beginCallBack()
                            G_showTipsDialog(getlocal("relic_game_taskPrompt5"))
                            self:refreshTaskTimes()
                            self:refreshTv(true)
                        end
                        relicVoApi:showTaskBeginSD(self.layerNum+1,self,cellData.idx,beginCallBack)
                    elseif status == 2 then
                        local function rCallBack()
                            self:refreshTv()
                            self:refreshRewardBox()
                        end
                        relicVoApi:requestTaskReward(rCallBack)
                    end
                end
            end

            -- 刷新任务
            local btnItem1, btnMenu = G_addBtn(cellBgSp, self.layerNum, ccp(0,0), nil, "newUI_replaceFlag.png","newUI_replaceFlag.png", btnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=3, scale=1.8})
            btnItem1:setAnchorPoint(ccp(0.5,0.5))
            btnItem1:setPosition(bgWidth-18, bgHeight-18)
            btnItem1:setTag(11)

            local taskStatus, leftTime = relicVoApi:getTaskStatus(cellData.idx)

            if taskStatus ~= 0 then
                btnItem1:setVisible(false)
                btnItem1:setEnabled(false)
            end

            self.taskStatusOldTb[cellData.idx] = taskStatus
            if taskStatus == 1 then

                local leftTimeLb = G_addWrapLb(cellBgSp, ccp(bgWidth-95, 85), GetTimeStrForFleetSlot(leftTime), G_getLS(20,16), 150, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center"})
                self.leftTimeLbTb[cellData.idx] = leftTimeLb

                G_addWrapLb(cellBgSp, ccp(G_getPx(leftTimeLb), 45), getlocal("serverwar_battle_ing"), G_getLS(20,16), 150, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
            else
                local btnPic = "newUI_btn4.png"
                local btnStr = getlocal("spy_dispatch")
                if taskStatus == 2 then
                    btnPic = "newUI_btn6.png"
                    btnStr = getlocal("daily_scene_get")
                end
                -- 任务按钮
                local btnItem2 = GetButtonItem6(btnPic,btnHandler,btnStr,G_getLS(20,16))
                btnMenu:addChild(btnItem2)
                btnItem2:setAnchorPoint(ccp(0.5,0.5))
                btnItem2:setPosition(bgWidth-95, 40)
                btnItem2:setTag(12)

                if taskStatus == 0 then
                    G_addWrapLb(cellBgSp, ccp(G_getPx(btnItem2), 85), GetTimeStrForFleetSlot(taskCfg.t), G_getLS(20,16), 150, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center"})
                end
            end
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function relicGameDialog:tick()

    if self:checkCanRefresh() == false then
        do return end
    end

    if self.pauseTick == true then
        do return end
    end

    if self.dataList then
        for k, v in pairs(self.dataList) do
            if self.leftTimeLbTb and self.leftTimeLbTb[v.idx] and G_isNull(self.leftTimeLbTb[v.idx]) == false then
                local taskStatus, leftTime = relicVoApi:getTaskStatus(v.idx)
                if taskStatus == 1 then
                    if leftTime > 0 then
                        self.leftTimeLbTb[v.idx]:setString(GetTimeStrForFleetSlot(leftTime))
                    end
                else
                    if self.taskStatusOldTb[v.idx] == 1 and taskStatus == 2 then
                        G_showLoginLoading()
                        self:refreshTv(true)
                        G_cancleLoginLoading()
                        do return end
                    end
                end
            end
        end
    end
end


