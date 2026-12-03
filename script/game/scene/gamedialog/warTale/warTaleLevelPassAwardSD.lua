-- 关卡通关奖励预览弹板
warTaleLevelPassAwardSD=newSmallDialog:new()

function warTaleLevelPassAwardSD:new(stageIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.stageIdx = stageIdx

    return nc
end

function warTaleLevelPassAwardSD:disposeOther() 

end

function warTaleLevelPassAwardSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_M.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local bgH = G_getH(bgSp)
    self.bgSprite = bgSp
    self.bgH = bgH
    self.bgW = G_getW(bgSp)
    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=8})
    -- 标题
    self.titleLb:setVisible(false)
    local titleBg = G_addSp(bgSp, ccp(self.bgW/2, bgH-40), "warTale_sdTitleBg.png", {childNum=2,anchorCcp=ccp(0.5, 1)})
    G_addLb(titleBg, getCenterPoint(titleBg), self.titleStr, G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5)})

    self.curStage = warTaleVoApi:getStageInfo(self.stageIdx)
    local rewardTb = {}
    local titleTb = {}
    local reward = warTaleVoApi:getRewardInfoByStageIdx(self.stageIdx)
    for k,v in pairs(reward) do
        local item = FormatItem(v,nil,true)
        local str = getlocal("warTale_rewardTitle"..k)
        table.insert(rewardTb,item)
        table.insert(titleTb,str)
    end
    self.titleTb = titleTb
    self.rewardTb = rewardTb

    self:initTv()
end

function warTaleLevelPassAwardSD:initTv()
    -- 礼包列表
    local tvY = 40
    local tvH = self.bgH-tvY-90
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.rewardTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgW, tvH),nil)
    self.rewardTv:setPosition(ccp(0,tvY))
    self.rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.rewardTv:setMaxDisToBottomOrTop(100)
    self.bgSprite:addChild(self.rewardTv)
end

function warTaleLevelPassAwardSD:eventHandler(handler,fn,idx,cel)
    local cellH = 140
    if fn=="numberOfCellsInTableView" then
        return #self.rewardTb
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconSize, iconSpaceX = 90, 10
        local rIdx = idx + 1

        local cellBg = G_addSp(cell, ccp((self.bgW)/2,cellH), "warTale_saBg.png", {anchorCcp=ccp(0.5,1)})

        local function initRewardTitle(rewardTitleStr, tableID)
            -- 奖励标题
            local rewardTitleLb = G_addLb(cellBg, ccp(15,G_getH(cellBg)-15), rewardTitleStr, G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5), fColor = G_ColorBlack})
            
            -- print("tableID  ====> " .. tableID )
            -- G_dayin(self.curStage)
            -- --看看能领奖励不 
            local btnStr = nil
            local canClick = true
            if self.curStage and self.curStage[1] and self.curStage[1] > 0 then --这个时候代表通关了
                local rewardStatus = self.curStage[3] 
                if self.curStage[1] == 2 then --完美通关
                    if rewardStatus[tableID] == 0 then --通关奖励没有领取
                        btnStr = getlocal("daily_scene_get")
                    elseif rewardStatus[tableID] == 1 then --通关奖励已经领取
                        btnStr = getlocal("activity_hadReward")
                        canClick = false
                    end
                else --普通通关
                    if tableID == 1 then
                        if rewardStatus[tableID] == 0 then --通关奖励没有领取
                            btnStr = getlocal("daily_scene_get")
                        elseif rewardStatus[tableID] == 1 then --通关奖励已经领取
                            btnStr = getlocal("activity_hadReward")
                            canClick = false
                        end
                    elseif tableID == 2 then
                        btnStr = getlocal("noReached")
                        canClick = false
                    end
                end
            else
                btnStr = getlocal("noReached")
                canClick = false
            end

            local btnX, btnY = G_getW(cellBg) - 55, 50
            if btnStr then
                if canClick then --按钮
                    local function sureHandler()
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        --去领取
                        warTaleVoApi:receiveAward(self.stageIdx, tableID, function()
                            --刷新下当前页面
                            self.curStage = warTaleVoApi:getStageInfo(self.stageIdx)
                            self.rewardTv:reloadData()

                            --刷新训练营关卡界面
                            eventDispatcher:dispatchEvent("warTale.refreshLevelDialog", {})
                        end )
                    end
                    --创建领取按钮
                    G_addBtn(cellBg, self.layerNum, ccp(btnX, btnY), btnStr, "warTale_sdbtn1.png", "warTale_sdbtn1.png", sureHandler, {anchorCcp=ccp(0.5,0.5),childNum=1,touchNum=4})
                else --仅仅是文字
                    local getMark = G_addSp(cellBg, ccp(btnX, btnY), "warTale_getMark2.png", {anchorCcp=ccp(0.5,0.5)})                
                    G_addLb(getMark, ccp(G_getW(getMark)/2,G_getH(getMark)/2), btnStr, G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5)})
                end
            end    
        end

        initRewardTitle(self.titleTb[rIdx], rIdx)

        -- 奖励图标
        local firstPosX = 40
        local iconY = 10+iconSize/2
        local rTb = self.rewardTb[rIdx]
        local index = 0
        for k, v in pairs(rTb) do
            if v then
                index = index + 1
                -- 图标
                local icon = G_getItemIcon(v, iconSize, true, self.layerNum)
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(firstPosX + (index - 1) * (iconSize + iconSpaceX), iconY))
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                cellBg:addChild(icon)

                -- 数量
                G_addLb(cellBg, ccp(icon:getPositionX()+iconSize-5,icon:getPositionY()-iconSize/2+5), "x" .. FormatNumber(v.num), 20, {anchorCcp = ccp(1, 0),childNum=3})
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end