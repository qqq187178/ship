-- 活动复活节探宝 成就任务奖励弹板
acFhjtbAchiTaskSD=newSmallDialog:new()

function acFhjtbAchiTaskSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acFhjtbAchiTaskSD:disposeOther()
    G_rj("public/acFhjtb/ac_fhjtb_bannerSD_v6.png")
end


function acFhjtbAchiTaskSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)

    self:addTopInfo()
    self:initTaskInfo()
end

function acFhjtbAchiTaskSD:addTopInfo()
    if self.topPanel then
        self.topPanel:removeFromParentAndCleanup(true)
        self.topPanel=nil
    end

    -- 成就点数
    local vo = acFhjtbVoApi:getAcVo()
    local bannerTop = G_addSp_noPlist(self.bgLayer, "public/acFhjtb/ac_fhjtb_bannerSD_v6.png", ccp(self.dialogWidth/2, self.dialogHeight-50), {anchorCcp=ccp(0.5, 1), childNum=0, layerNum=self.layerNum, touchNum=5})
    local achiPoint = acFhjtbVoApi:getAchiPoint()
    local needP = vo.acCfg.pointNeed
    self.achiLb = G_addWrapLb(bannerTop, ccp(20, G_getH(bannerTop)-10), getlocal("ac_fhjtb_achi_lbCur", {achiPoint}), G_getLS(20,18), G_getW(bannerTop)-30, {anchorCcp=ccp(0, 1),lbType="left", childNum=2, fColor=ccc3(255, 255, 255)})
    local des1 = G_addWrapLb(bannerTop, ccp(self.achiLb:getPositionX(), self.achiLb:getPositionY()-G_getH(self.achiLb)-15), getlocal("ac_fhjtb_achi_lbNeed", {needP}), G_getLS(22,16), 350, {anchorCcp=ccp(0, 1),lbType="left", childNum=2, fColor=ccc3(101, 227, 254)})
    local des2 = G_addWrapLb(bannerTop, ccp(self.achiLb:getPositionX(), des1:getPositionY()-G_getH(des1)-5), getlocal("ac_fhjtb_achi_lbDesc"), G_getLS(20,16), 350, {anchorCcp=ccp(0, 1),lbType="left", childNum=2, fColor=ccc3(255, 255, 255)})

    -- 奖励按钮
    local btnStr = getlocal("tender_preview")
    local bigRFlag = vo.bigr or 0
    local btnEnabled = true
    local btnPic = "newUI_btn5.png"
    if bigRFlag == 1 then -- 已领取
        btnStr = getlocal("activity_hadReward")
    else
        if needP > achiPoint then
            btnStr = getlocal("tender_preview")
        else
            btnStr = getlocal("daily_scene_get")
            btnPic = "newUI_btn6.png"
        end
    end
    local function getBigRFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if achiPoint >= needP and bigRFlag == 0 then -- 领奖
            local function reqCallFunc()
                self:refrehUI()

                if self.closeCallBack then
                    self.closeCallBack()
                end
            end
            acFhjtbVoApi:getAchBigR(reqCallFunc)
        else -- 奖励预览
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 600), nil, nil, {}, {vo.acCfg.bigR}, getlocal("ac_jjhd_award"))
        end
    end
    local btnX = G_getLS(G_getW(bannerTop)-20, G_getW(bannerTop))
    local btnR = G_addBtn(bannerTop, self.layerNum, ccp(btnX, G_getH(bannerTop)/2), btnStr, btnPic, btnPic, getBigRFunc, {anchorCcp=ccp(1, 0.5), childNum=4, touchNum=7})
    if bigRFlag == 1 then
        btnR:setEnabled(false)
    end
    self.topPanel= bannerTop
end

function acFhjtbAchiTaskSD:initTaskInfo()
    local tvY = 20
    local tvH = self.dialogHeight - 175 - tvY
    self.tData = acFhjtbVoApi:getTaskData()
    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acFhjtbAchiTaskSD:refrehUI()
    self.tData = acFhjtbVoApi:getTaskData()
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    -- 刷新顶部的成就点数
    self:addTopInfo()
end

function acFhjtbAchiTaskSD:eventHandler(handler, fn, idx, cel)
    local cellHeight = 140
    local cellW = self.dialogWidth
    if fn == "numberOfCellsInTableView" then
        return #self.tData
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(cellW, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local tIndex = idx + 1
        local tInfo = self.tData[tIndex]
        local tCfg = tInfo.cfg
        local sData = tInfo.tData
        local needSch = tCfg.value1
        local curSch = sData[1]
        local getRTime = sData[2]


        -- 背景
        local tBg = G_addScale9Sp(cell, ccp(cellW/2, cellHeight), "ac_fhtjb_achiTaskBg.png", CCRect(259,90,2,2), CCSizeMake(cellW-10, 137), {anchorCcp=ccp(0.5, 1), chilNum=1} )

        -- 任务标题
        local titleLb1 = G_addLb(tBg, ccp(G_getW(tBg)/2, G_getH(tBg)-15), getlocal("ac_fhjtb_achiTitle_"..tCfg.type) , G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=1})

        -- 任务描述
        local taskNameLb = G_addWrapLb(tBg, ccp(20, G_getH(tBg)-49), getlocal("ac_fhjtb_achi_"..tCfg.type, {curSch, tCfg.value2, needSch}), G_getLS(20,18), G_getW(tBg)-30, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=2, fColor=ccc3(168, 168, 168)})

        -- 领取按钮
        local function getFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if curSch >= needSch and getRTime <= 0 then -- 领奖
                local function reqCallFunc()
                    self:refrehUI()

                    if self.closeCallBack then
                        self.closeCallBack()
                    end
                end
        
                acFhjtbVoApi:getAchTaskR(tCfg.type, tCfg.index, reqCallFunc)
            else
                self:closeNew()
            end
        end
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnPic = "newUI_btn5.png"
        local btnEnabled = true
        if curSch >= needSch and getRTime <= 0 then
            btnStr = getlocal("daily_scene_get")
            btnPic = "newUI_btn6.png"
        elseif getRTime > 0 then
            btnStr = getlocal("activity_hadReward")
            btnEnabled = false
        end
        local btnGet = G_addBtn(tBg, self.layerNum, ccp(G_getW(tBg)-20, 53), btnStr, btnPic, btnPic, getFunc, {anchorCcp=ccp(1, 0.5), childNum=4, touchNum=4})
        btnGet:setEnabled(btnEnabled)

        -- 任务奖励展示
        local rewrdInfo = FormatItem(tCfg.r, nil, true)
        local iconSize = 60
        local iconInterval = 10
        local rewardIconY = 10 + iconSize/2

        local iconBeginX = 20
        for k, v in pairs(rewrdInfo) do
            local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            itemIcon:setAnchorPoint(ccp(0, 0.5))
            itemIcon:setPosition(ccp(iconBeginX + (k-1)*(iconSize + iconInterval), rewardIconY))
            tBg:addChild(itemIcon, 2)

            if v.type == "p" then
                G_showPropDetail2(v.key, itemIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
            end
    
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
            numLb:setAnchorPoint(ccp(1, 0))
            numLb:setPosition(itemIcon:getContentSize().width-5,5)
            itemIcon:addChild(numLb)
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