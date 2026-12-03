-- 抵抗叛军 （我团列表小弹板）
defenceEnemyAllianceListSD=smallDialog:new()

function defenceEnemyAllianceListSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function defenceEnemyAllianceListSD:init(bgSrc, size, layerNum, sData)
    
    self.layerNum=layerNum
    self.sData = sData

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local function close()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tfs = G_getLS(24,20)
    -- 标题
    local titleStr = getlocal("rebelReactor_lb37")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)

    local fontSize = G_getLS(20, 16)

    -- 底下的个人数据统计
    local rankTvBgY = self.bgSize.height - 50

    -- 底层背景
    local rankTvBgHeight = rankTvBgY - 20
    local tvBg = G_addScale9Sp(dialogBg, ccp(self.bgSize.width/2, rankTvBgY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width - 4, rankTvBgHeight), {anchorCcp=ccp(0.5, 1)})
    tvBg:setOpacity(180)

    -- 没数据的标签
    local hasNoDataLb = G_addLb(tvBg, getCenterPoint(tvBg), getlocal("serverWarLocal_noData"), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    hasNoDataLb:setVisible(#self.sData <= 0)

    self.tvWidth = self.bgSize.width - 10
    local cellH = 150

    -- tv
    local tvY = 25
    local tvHeight = rankTvBgY - 25
    if #self.sData > 0 then
        local function callFun(cell,idx,cellH)
            self:tvHandler(cell,idx,cellH)
        end
        local function callFun2(isMoved)
            self.isMoved = isMoved
        end
        self.tv = G_addTv(dialogBg, ccp((self.bgSize.width - self.tvWidth)/2, tvY), self.layerNum, CCSizeMake(self.tvWidth, tvHeight), callFun, callFun2, cellH, #self.sData)
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    return self.dialogLayer
    
end

function defenceEnemyAllianceListSD:tvHandler(cell,idx,cellH)

    local openFlag = defenceEnemyVoApi:getAcOpenFlag()
    local cellIndex = idx + 1
    local cellData = self.sData[cellIndex]
    local huid = cellData[13] -- 协防者Uid
    local hasHelper = (huid > 0) -- 是否有协防部队
    local totalTroopsNum = 0 -- 参战的部队总数（不包括空的）
    for i = 1, 3 do
        if cellData[i+2] and next(cellData[i+2]) ~= nil then
            totalTroopsNum = totalTroopsNum + 1
        end
    end

    if hasHelper then
        totalTroopsNum = totalTroopsNum + 1
    end
    local loseTb = cellData[8]
    local loseTroopNum = #loseTb -- 战败部队数
    local troopsAllTb = {next(cellData[3]) ~= nil, next(cellData[4]) ~= nil, next(cellData[5]) ~= nil, hasHelper}
    local troopStateData = defenceEnemyVoApi:getTroopsStatus(troopsAllTb, loseTb, cellData[7])

    local leftTroopNum = math.max(0, totalTroopsNum - loseTroopNum)
    if loseTb[loseTroopNum] == 4 then -- 协防部队失败了
        leftTroopNum = 0
    end

    local loseFlag = (leftTroopNum <= 0 and openFlag == 1) -- 是否失守
    -- local loseFlag = (v[2] ~= 1)

    local allianceName = cellData[12] -- 名字
    local uid = cellData[1] -- uid

    local headId = cellData[9] or playerVoApi:getDefaultPic(1) -- 头像相关
    local apic = cellData[10] or ""
    local bpic = cellData[11] or ""

    local fontSize = G_getLS(20, 16)
    local function nilFunc()
    end
    local backSprite = G_addScale9Sp(cell, ccp(self.tvWidth/2, cellH), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(self.tvWidth, cellH - 5), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=1, callFun=nilFunc, childNum=1})
    local bgW = G_getW(backSprite)
    local bgH = G_getH(backSprite)

    -- 头像
    local headBgWidth = 120
    local headBg = G_addScale9Sp(backSprite, ccp(20, bgH/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(headBgWidth, headBgWidth), {anchorCcp=ccp(0, 0.5)})
    headBg:setOpacity(0)
    local playerIcon = playerVoApi:getPlayerPhotoSpGroup(headId,{apic,bpic},"Icon_BG.png",nil)
            
    if playerIcon then
        playerIcon:setAnchorPoint(ccp(0.5, 0.5))
        playerIcon:setPosition(getCenterPoint(headBg))
        headBg:addChild(playerIcon,2)
        playerIcon:setScale(headBgWidth/playerIcon:getContentSize().height)
    end
    
    local lbX = headBg:getPositionX() + headBgWidth + 15
    local lbY = bgH - 20
    local lbInterval = 15

    -- 名字
    local fontSize = G_getLS(20, 18)

	local nameLb=G_addLb(backSprite, ccp(lbX, lbY), allianceName, fontSize, {anchorCcp=ccp(0, 1), fColor=G_ColorBlue})
    lbY = lbY - G_getH(nameLb) - lbInterval

    -- 部队战况
    local stateLb= G_addLb(backSprite, ccp(lbX, lbY), getlocal("rebelReactor_lb49"), fontSize, {anchorCcp=ccp(0, 1)})
    local barWidth = 25
    local barInterval = 10
    -- 战斗状态条
    local barBeginX = lbX + G_getW(stateLb) + 15
    local barY = lbY - G_getH(stateLb)/2
    for i=1, 4 do
        local barSpStr = ""
        if troopStateData[i] == 0 then -- 战败 红色
            barSpStr = "acDE_point_red.png"
        elseif troopStateData[i] == 1 then -- 战斗中 橙色
            barSpStr = "acDE_point_yellow.png"
        elseif troopStateData[i] == 2 then -- 备战中 绿色
            barSpStr = "acDE_point_green.png"
        elseif troopStateData[i] == 3 then -- 没部队 灰色
            barSpStr = "acDE_point_gray.png"
        end

        if loseFlag == true then -- 已经失败了的话就全变成红色的
            barSpStr = "acDE_point_red.png"
        end

        if barSpStr ~= "" then
            local barSp = G_addSp(backSprite, ccp(barBeginX, barY), barSpStr, {anchorCcp=ccp(0,0.5)})
            -- barSp:setScale(barWidth/G_getW(barSp))
            barBeginX = barBeginX + (barWidth + barInterval)
        end
    end
    lbY = lbY - G_getH(stateLb) - lbInterval

    local descStr = ""
    if openFlag == 1 then
        if defenceEnemyVoApi:getDefenceEndFlag() == 1 then
        else
            descStr = getlocal("rebelReactor_allTroopState_"..leftTroopNum)
        end

    end
    
	local descLb = G_addWrapLb(backSprite, ccp(lbX, lbY), descStr, fontSize, 280, {fColor=G_ColorWhite, anchorCcp=ccp(0, 1)})

    -- 按钮  
    local btnX = self.tvWidth - 75 
    local btnY = 70

    if loseFlag == true then
        G_addLb(backSprite, ccp(btnX, btnY), getlocal("rebelReactor_lb38"), fontSize, {anchorCcp=ccp(0.5, 0.5)})
    else
        if defenceEnemyVoApi:getDefenceEndFlag() == 1 then
            G_addLb(backSprite, ccp(btnX, btnY), getlocal("report_optimize_report_result3"), fontSize, {anchorCcp=ccp(0.5, 0.5)})
            do return end
        end
        
        local btnStr = ""
        local btnPic, btnPic1
        if hasHelper then -- 有协防部队
            btnPic, btnPic1 = "ac_common_btn15.png", "ac_common_btn16.png"
            btnStr = getlocal("rebelReactor_lb39")
        else -- 没有协防部队的
            btnPic, btnPic1 = "ac_common_btn17.png", "ac_common_btn18.png"
            btnStr = getlocal("rebelReactor_lb27")
        end
        local function btnClick()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            if hasHelper then -- 查看协防
                local function requestCallBack(helpTroopsData)
                    local function closeCallBack()
                        if huid == playerVoApi:getUid() then
                            self:close()
                        else
                            
                        end
                    end
                    local dataTb = {troopsData = helpTroopsData, nameStr = allianceName, headId = headId, apic = apic, bpic = bpic, huid = huid}
                    defenceEnemyVoApi:showHelperTroopsDetailSD(self.layerNum, dataTb, closeCallBack)
                end
                defenceEnemyVoApi:getOtherHelpTroops(huid, requestCallBack)
            else -- 求助（向这个人派遣协防队伍）
                local function callBack()
                    -- self:refresh()
                    local function callBack()
                    end
                    defenceEnemyVoApi:requestUserData(callBack)
                    self:close()
                end
                local openTimes = defenceEnemyVoApi:getOpenTimes()
                defenceEnemyVoApi:showHelpOtherSetTroopsDialog(self.layerNum, uid, openTimes, callBack)
            end
    
        end 
        local helpBtn = G_addBtn(backSprite, self.layerNum, ccp(btnX, btnY), btnStr, btnPic, btnPic1, btnClick, {touchNum=3, anchorCcp=ccp(0.5, 0.5), childNum=1})

    end
end

function defenceEnemyAllianceListSD:refresh()
    local function callBackFunc()
        if self:checkCanRefresh() == true then
            if self and self.tv then
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
    defenceEnemyVoApi:getAllianceData(callBackFunc)
end

function defenceEnemyAllianceListSD:dispose()

    self.layerNum = nil
    self.tv = nil
    self.sData = nil
    self.tvWidth = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end