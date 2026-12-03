-- 机甲领地玩法 主界面
mechaGameMainDialog = commonDialog:new()

function mechaGameMainDialog:new(callFunc, rInfo, extraRInfo, acRinfo)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    nc.callFunc = callFunc

    nc.rInfo = rInfo -- 之前已经采集到的奖励
    nc.extraRInfo = extraRInfo -- 额外获得的奖励
    nc.acRinfo = acRinfo

    nc.refeshInterval = 10 -- 刷新时间间隔
    nc.refreshTicker = 0 -- 刷新的计时器

    nc.lastEmptyIndex={} -- 刷新之前空箱子位置的index

    nc.showRewardArr={} -- 需要弹的奖励提示
    nc.updateFlag = false

    G_ap("public/acBsky/acBsky")
    G_ap("public/mechaGame/mechaGameImg1")
    G_ap("public/mechaGame/mechaGameEff")
    G_ap("public/towerDefence/tdMapCell")

    return nc
end

function mechaGameMainDialog:dispose()
    G_rp("public/acBsky/acBsky")
    G_rp("public/mechaGame/mechaGameImg1")
    G_rp("public/mechaGame/mechaGameEff")
    G_rp("public/towerDefence/tdMapCell")
    G_rj("public/mechaGame/mechaGame_area1.png")
    G_rj("public/mechaGame/mechaGame_area2.png")
    G_rj("public/mechaGame/mechaGame_botBg.png")
    G_rj("public/mechaGame/mechaGame_mainBg.jpg")
    self.updateFlag = false


    eventDispatcher:removeEventListener("mechaGame.res.change",self.changeFunc)
    self.changeFunc = nil

    -- eventDispatcher:removeEventListener("mechaGame.res.refresh",self.refreshListener)
    -- self.refreshListener = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end

function mechaGameMainDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    if self.titleLabel then
        self.titleLabel:setVisible(false)
    end

    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end

    if self.rInfo then
        local rData = {}
        rData[1] = self.rInfo
        if self.extraRInfo then
            rData[2] = self.extraRInfo
        end
        if self.acRinfo then
            rData[3] = self.acRinfo
        end
        table.insert(self.showRewardArr, rData)
        self:showRewardTips()
    end

    -- 资源状态发生变化的监听
    local function resChangeFunc(e, sData)
        self:pullDomainData(true) -- 同步自己领地的数据
    end
    self.changeFunc=resChangeFunc
    eventDispatcher:addEventListener("mechaGame.res.change",self.changeFunc)

    -- 背景
    G_addSp_noPlist(self.bgLayer, "public/mechaGame/mechaGame_mainBg.jpg", ccp(G_SW/2, G_SH), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 两个边界线
    local posY = {G_SH, 220}
    local lbColor = {ccc3(250, 115, 126), ccc3(113, 252, 224)}
    local lbY = {80, 60}
    for i = 1, 2, 1 do
        local areaBg = G_addSp_noPlist(self.bgLayer, "public/mechaGame/mechaGame_area"..i..".png", ccp(G_SW/2, posY[i]), {anchorCcp=ccp(0.5, 1), childNum=2})
        G_addLb(areaBg, ccp(G_getW(areaBg)/2, lbY[i]), getlocal("mechaGame_lb_area"..i), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=lbColor[i]})
    end

    local botBtnBg = G_addSp_noPlist(self.bgLayer, "public/mechaGame/mechaGame_botBg.png", ccp(G_SW, 0), {anchorCcp=ccp(1, 0), childNum=4})

    self.topLineY = G_SH-92-40 -- 顶部边界线位置
    self.botLineY = 185+40 -- 底部边界线位置

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-30, G_SH-35), 7, "mechaGame_lb_info", {touchNum=5, childNum=4, anchorCcp=ccp(0.5, 0.5), paramTb={}})

    self.curUid = mechaGameVoApi:getCurUid()
    self.selfUid = playerVoApi:getUid()

    if self.curUid ~= nil and G_checkIsSameNumber(self.curUid, self.selfUid) == false then
        local function getCallBack(dmginfo)
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:updateUI(false) -- 停在别人领地界面的初始化
            end
        end
        mechaGameVoApi:getResDetail(self.curUid, getCallBack)
    else
        self:updateUI() -- 自己领地界面的初始化
    end

    --退出、日志、特权按钮
    local exitBtnY = 152
    local selfBtnInfo = {
        {"mechaGame_btnExit.png", nil, ccp(35, exitBtnY)}, -- 退出
        {"mechaGame_btnLog.png", getlocal("serverwar_point_record"), ccp(105, exitBtnY), -5}, -- 日志
        {"mechaGame_btnPri.png", getlocal("dailyTask_sub_title_4"), ccp(G_SW-60, exitBtnY+10), 25} -- 特权
    }
    for i = 1, #selfBtnInfo, 1 do
        local function selfBtnHandler(tag, obj)
            -- if G_checkClickEnable()==false then
            --     do
            --         return
            --     end
            -- else
            --     base.setWaitTime=G_getCurDeviceMillTime()
            -- end
            PlayEffect(audioCfg.mouseClick)

            if tag == 1001 then -- 退出
                if self.callFunc then
                    self.callFunc()
                end
                self:close()
            elseif tag == 1002 then -- 日志
                local function callFunc()
                    self.curUid = mechaGameVoApi:getCurUid()
                    self:updateUI(false)
                end
                mechaGameVoApi:showCollectLogSD(self.layerNum+1, callFunc)
            elseif tag == 1003 then -- 特权
                mechaGameVoApi:showPrivilegeSD(self.layerNum+1)
            end
    
        end
        local btnTop = G_addBtn(self.bgLayer, self.layerNum, selfBtnInfo[i][3], nil, selfBtnInfo[i][1], selfBtnInfo[i][1], selfBtnHandler, {anchorCcp=ccp(0.5,0.5), childNum=6, touchNum=4, ftag=11, tag=1000+i, fsize=G_getLS(20,18)})
        if selfBtnInfo[i][2] then
            local btnLb = G_addLb(btnTop, ccp(G_getW(btnTop)/2, selfBtnInfo[i][4]), selfBtnInfo[i][2], G_getLS(16, 16), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=ccc3(255, 255, 255)})
            -- G_addWrapLb(btnTop, ccp(G_getW(btnTop)/2, selfBtnInfo[i][4]), selfBtnInfo[i][2], G_getLS(16,16), 70, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center",fColor=ccc3(255, 255, 255)})
            if i==3 then
                G_addScale9Sp(btnLb, getCenterPoint(btnLb), "mechaGame_lbBg.png", CCRect(14,14,1,1), CCSizeMake(G_getW(btnLb)+10, 28), {anchorCcp=ccp(0.5, 0.5), childNum=-1})
            end
        end
    end
end

-- 获得奖励提示
function mechaGameMainDialog:showRewardTips()
    local showLen = SizeOfTable(self.showRewardArr)
    if showLen > 0 then
        if self.effLayer and G_isNull(self.effLayer) == false then -- 当前有正在展示奖励提示
            do return end
        else
            self.effLayer = CCLayer:create()
            self.effLayer:setAnchorPoint(ccp(0,0))
            self.effLayer:setPosition(0, 0)
            self.bgLayer:addChild(self.effLayer, 10)
        end

        local rData = self.showRewardArr[1]

        local rFormat = {}
        local rAdd = {}
    
        local function bgTouch()
            if self.effLayer and G_isNull(self.effLayer) == false then
                self.effLayer:removeFromParentAndCleanup(true)
                self.effLayer = nil
            end
            -- FormatItem2(rAdd, true, false, nil, nil, nil, true)

            table.remove(self.showRewardArr, 1) --（把正在展示的奖励移除 先进先出）
            if SizeOfTable(self.showRewardArr) > 0 then
                self:showRewardTips()
            end
        end
        local effBg = G_addScale9Sp(self.effLayer, ccp(G_SW/2, G_SH/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=165, touchNum=7, layerNum=self.layerNum, callFun=bgTouch})
    
        local rBg = G_addSp(effBg, ccp(G_getW(effBg)/2, G_getH(effBg)/2), "ac_bsky_bkg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
        local bw=G_getW(rBg)
        local bh=G_getH(rBg)
    
        local sx=G_SW*0.5
        local sy=bh-25
        G_addOneEff(rBg, ccp(sx,sy), 15, "ac_bsky_titleEff", {delay = 0.08, childNum=1, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        G_addLb(rBg, ccp(sx,sy), getlocal("ac_bsky_get_title"), G_getLS(32,25), {anchorCcp=ccp(0.5,0.5), isBold=true, childNum=10, fColor=ccc3(255, 252, 223)})
        
        -- 正常获得的奖励
        local rInfo = FormatItem(rData[1], nil, true)
        for k, v in pairs(rInfo) do
            table.insert(rFormat, {v})
            table.insert(rAdd, v)
        end
        -- 额外获得的奖励
        if rData[2] then
            local rInfo_extra = FormatItem(rData[2], nil, true)
            for k, v in pairs(rInfo_extra) do
                table.insert(rFormat, {v, true})
                table.insert(rAdd, v)
            end
        end
        -- 活动获得的奖励
        if rData[3] then
            local rInfo_extra = FormatItem(rData[3], nil, true)
            for k, v in pairs(rInfo_extra) do
                table.insert(rFormat, {v, false, true})
                table.insert(rAdd, v)
            end
        end
        
        local rNum = SizeOfTable(rFormat)
        local iconW = 80
        local iconBeginY=bh-150
        local iconInterval = 30
        local iconIntervalY = 45
        local sxIcon=G_getCenterSx(bw, iconW, rNum, iconInterval)
        local eachLineNum = 5
    
        if rNum > 5 then
            iconW = 80
            iconInterval = 30
            iconBeginY=bh-140
    
            sxIcon=G_getCenterSx(bw, iconW, 5, iconInterval)
        end
    
        if rNum > 15 then
            local tvY = 45
            local tvH = 260
            local tvSize = CCSizeMake(bw, tvH)
            local lineNum = math.ceil(rNum)/5
            local cellH = iconW+iconIntervalY
            local function tvCallBack(handler,fn,index,cel)
                if fn=="numberOfCellsInTableView" then
                    return lineNum
                elseif fn=="tableCellSizeForIndex" then
                    return  CCSizeMake(bw,cellH)
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()
    
                    for i = 1, eachLineNum, 1 do
                        local rIndex = index*eachLineNum + i
    
                        local rInfo = rFormat[rIndex][1]
                        local isExtra = rFormat[rIndex][2]
                        local isAc = rFormat[rIndex][3]
    
                        local showIcon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
                        showIcon:setAnchorPoint(ccp(0.5, 0.5))
                        local iconY = 5 + iconW/2
                        local numRemainder = i%eachLineNum
                        if numRemainder == 0 then
                            numRemainder = 5
                        end
                        local iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
                        showIcon:setPosition(ccp(iconX, iconY))
                        showIcon:setTouchPriority(-(self.layerNum-1)*20-7)
                        cell:addChild(showIcon, 1)

                        if isExtra == true then -- 额外奖励的标志
                            G_addLb(cell, ccp(showIcon:getPositionX(), showIcon:getPositionY()+iconW/2+5), getlocal("ac_zjzb_lb7"), G_getLS(20, 14), {anchorCcp=ccp(0.5, 0), childNum=2})
                        elseif isAc == true then -- 额外奖励的标志
                            G_addLb(cell, ccp(showIcon:getPositionX(), showIcon:getPositionY()+iconW/2+5), getlocal("activity_awardLabel"), G_getLS(20, 14), {anchorCcp=ccp(0.5, 0), childNum=2})
                        end
                
                        local numLb=G_addLb(cell, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..rInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
                    end
    
                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded" then
                end
            end
            local hd=LuaEventHandler:createHandler(tvCallBack)
            local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
            tv:setTableViewTouchPriority(-(self.layerNum-1)*20-9)
            tv:setMaxDisToBottomOrTop(100)
            tv:setPosition(0, tvY)
            rBg:addChild(tv, 2)
    
            G_addScale9Sp(rBg, ccp(0, 0), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(bw, bh), {anchorCcp=ccp(0, 0), childNum=1, opacity=0, touchNum=6, layerNum=self.layerNum})
    
            -- 防止点穿
            local touchBlockTop=G_addScale9Sp(rBg, ccp(bw/2, tvY+tvSize.height), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=bgTouch})
            local touchBlockBottom=G_addScale9Sp(rBg, ccp(bw/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=bgTouch})
        else
    
            for k, v in pairs(rFormat) do
                local rInfo = v[1]
                local isExtra = v[2]
                local isAc = v[3]
                
                local showIcon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
                showIcon:setAnchorPoint(ccp(0.5, 0.5))
                local iconX = sxIcon+(k-1)*(iconW+iconInterval)
                local iconY = iconBeginY
                if rNum > 5 then
                    local numRemainder = k%eachLineNum
                    local numQuotient = math.ceil(k/eachLineNum)
                    if numRemainder == 0 then
                        numRemainder = 5
                    end
                    iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
                    iconY = iconBeginY - (numQuotient - 1) * (iconIntervalY+iconW)
                end
                showIcon:setPosition(ccp(iconX, iconY))
                showIcon:setTouchPriority(-(self.layerNum-1)*20-6)
                rBg:addChild(showIcon, 1)

                local lbStr = ""
                if isExtra == true then -- 额外奖励的标志
                    lbStr = getlocal("ac_zjzb_lb7")
                elseif isAc == true then -- 额外奖励的标志
                    lbStr = getlocal("activity_awardLabel")
                end
                G_addWrapLb(rBg, ccp(showIcon:getPositionX(), showIcon:getPositionY()+iconW/2+5), lbStr, G_getLS(20, 14), iconW+20, {anchorCcp=ccp(0.5, 0), childNum=2, lbType="center"})

                local numLb=G_addLb(rBg, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..rInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
            end
        
        end
    
        G_addLb(rBg, ccp(bw/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})
    end
end

function mechaGameMainDialog:updateUI(selfFlag, isFromTick)
    if self.updateFlag == false then
        self.updateFlag = true
    elseif isFromTick == true then
        do return end
    end
    local isSelf = true
    if selfFlag ~= nil then
        isSelf = selfFlag
    end
    self.curDomainInfo = mechaGameVoApi:getDomainData(isSelf)

    self:refreshBoxContent()
    self:refreshBottomInfo()

    if isSelf == true then
        self:resetEmptyPosTb()
    end
    self.refreshTicker = 0
    self.updateFlag = false
end

-- 抢箱子主体
function mechaGameMainDialog:refreshBoxContent()
    if self.boxBg then
        self.boxBg:removeFromParentAndCleanup(true)
        self.boxBg = nil
    end
    self.boxBg = CCLayer:create()
    self.boxBg:setAnchorPoint(ccp(0,0))
    self.boxBg:setPosition(0, 0)
    self.bgLayer:addChild(self.boxBg, 3)

    local boxList = self.curDomainInfo.boxList or {}
    for i = 1, #boxList, 1 do
        local bInfo = boxList[i]
        if bInfo and next(bInfo) ~= nil then
            self:addBox(self.boxBg, i)
        end
    end
end

-- 单个箱子的抢夺信息
function mechaGameMainDialog:addBox(parent, i)
    -- 箱子初始位置
    local boxInfo = self.curDomainInfo.boxList[i]
    if boxInfo and next(boxInfo) ~= nil then
        local boxPos, dirFlag, leftTime = self:getBoxPos(i)
        local boxPicStr = mechaGameVoApi:getResPic(boxInfo[2])
        local boxSp = G_addSp(parent, boxPos, boxPicStr, {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
        self["boxSp"..i] = boxSp

        local isSelf = self:checkIsSelf()

        if isSelf == true and self.lastEmptyIndex["pos_"..i] == true then -- 一个刷新物资的特效
            G_addOneEff(boxSp, ccp(G_getW(boxSp)/2, -55), 9, "mechaGame_eff1_",{isRemove=true,isOne=true,startIdx=0,scale=1,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5, 0)})
        end

        if boxSp and dirFlag ~= -1 then
            local endY = dirFlag == 0 and self.botLineY or self.topLineY
            self["boxSp"..i]:runAction(G_getActionSequence({CCMoveTo:create(leftTime,ccp(self["boxSp"..i]:getPositionX(), endY))}))
        end

        local function boxTouch()
            -- if G_checkClickEnable()==false then
            --     do
            --         return
            --     end
            -- else
            --     base.setWaitTime=G_getCurDeviceMillTime()
            -- end
            PlayEffect(audioCfg.mouseClick)

            local isSelf = self:checkIsSelf()
            if isSelf == false and boxInfo[3] == 1 then
                G_showTipsDialog(getlocal("mechaGame_lb_canNotCollect2"))
                do return end
            end
            local function refreshFunc()
                self:updateUI(isSelf) -- 点箱子之后的操作（撤回、加人之类之后的刷新）
            end
            mechaGameVoApi:showResInfoSD(isSelf, i, refreshFunc, self.layerNum+1)
        end
        local boxTouch = G_addScale9Sp(boxSp, getCenterPoint(boxSp), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(100, 100), {anchorCcp=ccp(0.5, 0.5), opacity=0, layerNum=self.layerNum, touchNum=3, callFun=boxTouch, childNum=4})

        local bid = boxInfo[2]
        local boxCfg = mechaGameVoApi:getBoxCfg(bid)

        -- 等级
        local bgStr = "newUI_lvBg.png"
        local bgReact = CCRect(22,11,1,8)
        local lbColorTb = {ccc3(103, 237, 113), ccc3(77, 192, 255), ccc3(177, 105, 243)}
        if boxCfg.bgQuality >= 2 then
            bgStr = "mechaGame_lvBg"..boxCfg.bgQuality..".png"
            bgReact = CCRect(5, 10, 1, 1)
        end
        local lvBkg=G_addScale9Sp(boxSp, ccp(G_getW(boxSp)/2, 10), bgStr, bgReact, CCSizeMake(75, 24), {anchorCcp=ccp(0.5, 1), childNum=1})
        G_addLb(lvBkg, G_getC(lvBkg), G_LV()..boxCfg.boxLv, 16, {anchorCcp=ccp(0.5,0.5), fColor=lbColorTb[boxCfg.lvQuality]})

        local timeLbY = G_getH(boxSp) + 5
        local arrowPosY = 250
        local shipY = 180
        local timeColor = G_ColorRed
        if dirFlag == 0 then
            timeLbY =  -25
            timeColor = G_ColorGreenNew
            arrowPosY = -30 
        end

        local shipY_self = -47
        -- 时间
        local timeLb = G_addLb(boxSp, ccp(G_getW(boxSp)/2, timeLbY), "", 16, {anchorCcp=ccp(0.5,0.5), tag=111, childNum=5, fColor=timeColor})
        if leftTime and leftTime > 0 then
            timeLb:setString(GetTimeStrForFleetSlot(leftTime))
        end
        -- 时间底
        local timeBg = G_addSp(timeLb, getCenterPoint(timeLb), "mechaGame_timeBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=-1, noTouch=true})
        timeBg:setVisible(leftTime and leftTime > 0)
        -- 方向箭头
        local waterRotation
        local waterEffY
        if dirFlag == -1 then -- 箱子不动的时候
            G_addOneEff(boxSp, ccp(G_getW(boxSp)*0.5, G_getH(boxSp)*0.5-15), 9, "mechaGame_boxEff_", {anchorCcp=ccp(0.5,0.5), delay=0.1, childNum=-1, blendInfo={GL_SRC_ALPHA,GL_ONE}, scale=1, startIdx=0})

            -- 箱子上下浮动
            self:addMoveAction(boxSp)
        else
            G_addSp(boxSp, ccp(G_getW(boxSp)/2, arrowPosY), "mechaGame_arrowMap"..dirFlag..".png", {anchorCcp=ccp(0.5, 1), childNum=1, noTouch=true})
            if dirFlag == 0 then
                waterRotation = 90
                waterEffY = G_getH(boxSp)*0.5 - 60
            else
                waterRotation = -90
                waterEffY = G_getH(boxSp)*0.5 - 60
            end
        end

        if waterRotation then
            local boxWater = G_addOneEff(boxSp, ccp(G_getW(boxSp)*0.5, G_getH(boxSp)*0.5), 10, "td_ship_water", {anchorCcp=ccp(0.5,0.5), delay=0.1, childNum=-1, isblend=false, scale=0.8})
            boxWater:setRotation(waterRotation)
        end

        local pic2 = playerVoApi:getPicOther() or {} -- 自己的头像框、挂件信息
        local selfInfo = self.curDomainInfo.uinfo
        local enemyInfo = boxInfo[7][3]
        if self.curUid ~= nil and G_checkIsSameNumber(self.curUid, self.selfUid) == false then -- 不是自己的领地
            if next(boxInfo[7]) ~= nil then
                enemyInfo = boxInfo[7][3]
            else
                enemyInfo = {playerVoApi:getUid(), playerVoApi:getPlayerName(), playerVoApi:getPic(), pic2[1] or "", pic2[2] or ""}
            end
        else
            selfInfo = {playerVoApi:getUid(), playerVoApi:getPlayerName(), playerVoApi:getPic(), pic2[1] or "", pic2[2] or ""}
        end
        -- 抢夺方的头像以及船只数量
        if enemyInfo then
            local shipNum = boxInfo[7][2] or 0
            if shipNum > 0 then
                local shipSp = G_addSp(boxSp, ccp(G_getW(boxSp)/2, shipY), "mechaGame_fleet1.png", {anchorCcp=ccp(0.5, 1), childNum=3, noTouch=true})
                
                local effSp = G_addOneEff(shipSp, ccp(G_getW(shipSp)*0.5, G_getH(shipSp)*0.5), 10, "td_ship_water", {anchorCcp=ccp(0.5,0.5), delay=0.1, childNum=-1, isblend=false, scale=0.8})
                effSp:setRotation(-90)

                local numBg = G_addSp(shipSp, ccp(G_getW(shipSp)-10, 15), "mechaGame_fleetNumBg.png", {anchorCcp=ccp(1, 0), childNum=1, noTouch=true})
                G_addLb(numBg, getCenterPoint(numBg), getlocal("fireLand_bloodNum", {shipNum}), 16, {anchorCcp=ccp(0.5,0.5)})

                -- 头像
                local params = {posX=G_getW(boxSp)/2, posY=shipY+30, headWidth=40, parent=boxSp, pic=enemyInfo[3], border=enemyInfo[4], add=enemyInfo[5]}
                G_addPhotoCommon(params, true)
            end
        end
        -- 被抢夺方的头像以及船只数量
        if next(boxInfo[6]) ~= nil then
            local shipNum = boxInfo[6][2] or 0
            if shipNum > 0 then
                local shipSp = G_addSp(boxSp, ccp(G_getW(boxSp)/2, shipY_self), "mechaGame_fleet0.png", {anchorCcp=ccp(0.5, 1), childNum=3, noTouch=true})
                
                local effSp = G_addOneEff(shipSp, ccp(G_getW(shipSp)*0.5, G_getH(shipSp)*0.5), 10, "td_ship_water", {anchorCcp=ccp(0.5,0.5), delay=0.1, childNum=-1, isblend=false, scale=0.8})
                effSp:setRotation(90)

                local numBg = G_addSp(shipSp, ccp(G_getW(shipSp)-20, 10), "mechaGame_fleetNumBg.png", {anchorCcp=ccp(1, 0), childNum=1, noTouch=true})
                G_addLb(numBg, getCenterPoint(numBg), getlocal("fireLand_bloodNum", {shipNum}), 16, {anchorCcp=ccp(0.5,0.5)})

                -- 头像
                local params = {posX=G_getW(boxSp)/2, posY=shipY_self-122, headWidth=40, parent=boxSp, pic=selfInfo[3], border=selfInfo[4], add=selfInfo[5]}
                G_addPhotoCommon(params, true)
            end
        end
        -- 箱子外边的保护罩
        local lockFlag = boxInfo[3]
        if lockFlag == 1 then
            G_addSp(boxSp, ccp(G_getW(boxSp)/2, G_getH(boxSp)-10), "mechaGame_protect.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, noTouch=true})
        end
    end

end

-- 上下浮动
function mechaGameMainDialog:addMoveAction(effSp)
    local posx, posy = effSp:getPosition()
    local delay = CCDelayTime:create(math.random() * 2)
    local moveto = CCMoveTo:create(1.0, ccp(posx, posy + 3))
    local moveback = CCMoveTo:create(1.0, ccp(posx, posy))
    local moveArr = CCArray:create()
    moveArr:addObject(delay)
    moveArr:addObject(moveto)
    moveArr:addObject(moveback)
    local moveSeq = CCSequence:create(moveArr)
    effSp:runAction(CCRepeatForever:create(moveSeq))
end

-- 获取某个箱子当前的位置、运动方向
function mechaGameMainDialog:getBoxPos(bIndex)
    local maxBoxNum = mechaGameVoApi:getConfig("boxNum")
    local distance = self.topLineY - self.botLineY -- 整体的路程
    local intervalX = 35
    local boxW = 85
    local beginX = (G_SW-intervalX*(maxBoxNum-1)-boxW*maxBoxNum)/2+boxW/2
    -- x
    local bx = beginX + (bIndex-1)*(boxW+intervalX)

    -- y
    local isSelf = self:checkIsSelf()
    local boxData = self.curDomainInfo.boxList[bIndex]
    local yPer, dirFlag, leftTime, by
    if boxData and next(boxData) ~= nil then
        yPer, dirFlag, leftTime = mechaGameVoApi:getBoxPosInfoNew(boxData[4], boxData[5], boxData[6], boxData[7], isSelf)
    end
    -- local yPer, dirFlag, leftTime = mechaGameVoApi:getBoxPosInfoNew(boxData[4], boxData[5], boxData[6], boxData[7], isSelf)
    -- mechaGameVoApi:getBoxPosInfo(isSelf, bIndex)

    if yPer then
        by = self.botLineY + distance*yPer
    end

    return ccp(bx, by), dirFlag, leftTime
end

-- 下方的回收队信息以及按钮
function mechaGameMainDialog:refreshBottomInfo()
    if self.botBg then
        self.botBg:removeFromParentAndCleanup(true)
        self.botBg = nil
    end
    self.botBg = CCLayer:create()
    self.botBg:setAnchorPoint(ccp(0,0))
    self.botBg:setPosition(0, 0)
    self.bgLayer:addChild(self.botBg, 5)

    local isSelf = self:checkIsSelf()

    -- 回收队信息
    local function showHouseInfo()
        if isSelf == false then
            do return end
        end

        -- if G_checkClickEnable()==false then
        --     do
        --         return
        --     end
        -- else
        --     base.setWaitTime=G_getCurDeviceMillTime()
        -- end
        PlayEffect(audioCfg.mouseClick)

        local function closeCallFunc(isSelf)
            self.curUid = mechaGameVoApi:getCurUid()
            self:updateUI(isSelf) -- 召回等操作之后的刷新
        end
        mechaGameVoApi:showTeamDialog(self.layerNum+1, closeCallFunc)
    end
    -- local photoBg = G_addScale9Sp(self.botBg, ccp(0, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(114, 114), {anchorCcp=ccp(0, 0), opacity=0, layerNum=self.layerNum, touchNum=4, callFun=showHouseInfo, childNum=1})
    local photoBg = G_addSp(self.botBg, ccp(0, 0), "mechaGame_houseSelf.png", {anchorCcp=ccp(0, 0), layerNum=self.layerNum, touchNum=4, callFun=showHouseInfo, childNum=1})
    -- 头像
    -- local params = {}
    -- params.posX = G_getW(photoBg)/2
    -- params.posY = G_getH(photoBg)/2
    -- params.headWidth = 110
    -- params.parent = photoBg
    -- params.pic = 1
    -- params.border = ""
    -- params.add = ""
    -- G_addPhotoCommon(params, true)


    -- 等级信息
    local lvLbBg = G_addScale9Sp(photoBg, ccp(115, G_getH(photoBg)), "mechaGame_lbBg.png", CCRect(14,14,1,1), CCSizeMake(G_SW-115, 28), {anchorCcp=ccp(0, 1), childNum=1})
    local houseLv = self.curDomainInfo and self.curDomainInfo.mainlv or 1
    G_addLb(lvLbBg, ccp(2, G_getH(lvLbBg)/2), getlocal("mechaGame_lb_houseLv", {houseLv}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})

    -- 回收队空闲信息
    local fleetNumBg = G_addSp(photoBg, ccp(G_getW(photoBg)-2, 2), "item_numBg.png", {anchorCcp=ccp(1, 0), childNum=4, opacity=255})
    if isSelf == true then
        local freeFleetNum = mechaGameVoApi:getFreeFleetNum()
        local totalFleetNum = self.curDomainInfo.shipnum
        G_addLb(fleetNumBg, ccp(G_getW(fleetNumBg)-3, G_getH(fleetNumBg)/2), getlocal("activity_fqdzz_num", {freeFleetNum, totalFleetNum}), G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=1})
    else
        -- 归属者名字
        local nameStr = ""
        if self.curDomainInfo and self.curDomainInfo.uinfo then
            local uInfo = self.curDomainInfo.uinfo
            if type(uInfo[2]) == "string" then
                nameStr = uInfo[2]
            elseif type(uInfo[2]) == "table" then
                nameStr = G_getRobotName(uInfo[2][1], uInfo[2][2], uInfo[2][3])
            end
        end
        if nameStr ~= "" then
            G_addWrapLb(fleetNumBg, ccp(G_getW(fleetNumBg)-3, G_getH(fleetNumBg)/2), nameStr, G_getLS(16,12), G_getW(photoBg)-5, {anchorCcp=ccp(1, 0.5), childNum=5, lbType="right"})
        end
    end

    local otherBtnY = 55
    local otherBtnInfo = { -- 自己的领地
        {"mechaGame_btnChallenge.png", getlocal("mechaGame_btn_challenge"), ccp(165, otherBtnY), 2001}, -- 关卡
        {"mechaGame_btnShop.png", getlocal("mechaGame_btn_shop"), ccp(275, otherBtnY), 2002}, -- 商店
        {"mechaGame_btnSearch.png", getlocal("mechaGame_btn_search"), ccp(385, otherBtnY), 2003}, -- 刷新
        {"mechaGame_btnSnatch.png", getlocal("mechaGame_btn_snatch"), ccp(495, otherBtnY), 2004}, -- 抢夺
    }
    if isSelf == false then -- 在别人的领地
        otherBtnInfo = {
            {"mechaGame_btnBack.png", getlocal("mechaGame_btn_back"), ccp(165, otherBtnY), 2005}, -- 回家
            {"mechaGame_btnShop.png", getlocal("mechaGame_btn_shop"), ccp(275, otherBtnY), 2002}, -- 商店
            {"mechaGame_btnSnatch.png", getlocal("mechaGame_btn_snatch"), ccp(385, otherBtnY), 2004}, -- 抢夺
        }
    end

    for i = 1, #otherBtnInfo, 1 do
        local function selfBtnHandler(tag, obj)
            -- if G_checkClickEnable()==false then
            --     do
            --         return
            --     end
            -- else
            --     base.setWaitTime=G_getCurDeviceMillTime()
            -- end
            PlayEffect(audioCfg.mouseClick)

            if tag == 2001 then -- 关卡
                local function closeCallFunc()
                    self:updateUI()
                end
                mechaGameVoApi:showChallengeListSD(self.layerNum+1, callFunc)
            elseif tag == 2002 then -- 商店
                mechaGameVoApi:showShopDialog(self.layerNum+1)
            elseif tag == 2003 then -- 刷新                
                local function refreshCallBack()
                    self:updateUI()
                end
                mechaGameVoApi:showRefreshConfirmSD(self.layerNum+1, refreshCallBack)
            elseif tag == 2004 then -- 抢夺
                local function closeCallFunc()
                    self.curUid = mechaGameVoApi:getCurUid()
                    self:updateUI(false)
                end
                mechaGameVoApi:showSearchDialog(self.layerNum+1, closeCallFunc)
            elseif tag == 2005 then -- 回家
                local uid = playerVoApi:getUid()
                self.curUid = uid
                mechaGameVoApi:setCurUid(uid)
                self:updateUI(true)
            end
        end
        local btnBot = G_addBtn(self.botBg, self.layerNum, otherBtnInfo[i][3], nil, otherBtnInfo[i][1], otherBtnInfo[i][1], selfBtnHandler, {anchorCcp=ccp(0.5,0.5), childNum=5, touchNum=4, ftag=11, tag=otherBtnInfo[i][4], fsize=G_getLS(20,18)})
        if otherBtnInfo[i][4] == 2003 then
            self.freeNumRed = G_addSp(btnBot, ccp(G_getW(btnBot), G_getH(btnBot)), "newNumBg.png", {anchorCcp=ccp(1, 1), scale=0.8, noTouch=true})

            local freeNum = mechaGameVoApi:getNextRefreshLeftTime()
            self.freeNumRed:setVisible(freeNum > 0)
        elseif otherBtnInfo[i][4] == 2002 then
            self.shopRed = G_addSp(btnBot, ccp(G_getW(btnBot), G_getH(btnBot)), "newNumBg.png", {anchorCcp=ccp(1, 1), scale=0.8, noTouch=true})

            local showFlag = mechaGameVoApi:checkShowShopRed()
            self.shopRed:setVisible(showFlag == true)
        end
        if otherBtnInfo[i][2] then
            G_addWrapLb(self.botBg, ccp(otherBtnInfo[i][3].x, otherBtnInfo[i][3].y - 35), otherBtnInfo[i][2], G_getLS(20,16), 105, {anchorCcp=ccp(0.5, 0.5), childNum=6, lbType="center",fColor=ccc3(227, 225, 140)})
        end
        if i == #otherBtnInfo then
        else
            G_addSp(self.botBg, ccp(otherBtnInfo[i][3].x + 55, otherBtnInfo[i][3].y - 20), "mechaGame_line.png", {anchorCcp=ccp(0.5, 0.5), childNum=4})
        end
    end
end

function mechaGameMainDialog:resetEmptyPosTb()
    self.lastEmptyIndex = {}
    if self.curDomainInfo then
        for i = 1, #self.curDomainInfo.boxList, 1 do
            if self.curDomainInfo.boxList[i] and next(self.curDomainInfo.boxList[i]) ~= nil then
                self.lastEmptyIndex["pos_"..i] = false
            else
                self.lastEmptyIndex["pos_"..i] = true
            end
        end
    end
end

function mechaGameMainDialog:tick()
    local needGetSelfData = false
    -- 刷新抢箱子的时间
    if self.curDomainInfo then
        for i = 1, #self.curDomainInfo.boxList, 1 do
            if self.curDomainInfo.boxList[i] and next(self.curDomainInfo.boxList[i]) ~= nil then
                local boxPos, dirFlag, leftTime = self:getBoxPos(i)
                if self["boxSp"..i] and dirFlag ~= -1 and leftTime and leftTime > 0 then
                    local timeLb = self["boxSp"..i]:getChildByTag(111)
                    if timeLb and tolua.cast(timeLb, "CCLabelTTF") then
                        timeLb:setString(GetTimeStrForFleetSlot(leftTime))
                    end

                elseif dirFlag ~= -1 and leftTime and leftTime <= 0 then
                    self.refreshTicker = self.refeshInterval
                    needGetSelfData = true
                end
            end
        end
    end

    -- 定时同步数据
    if self.refreshTicker >= self.refeshInterval then
        self:pullDomainData(needGetSelfData)
    end
    self.refreshTicker = self.refreshTicker + 1

    local isSelf = self:checkIsSelf()

    if isSelf == true and G_isNull(self.freeNumRed) == false then
        local freeNum = mechaGameVoApi:getNextRefreshLeftTime()
        self.freeNumRed:setVisible(freeNum > 0)
    end

    if G_isNull(self.shopRed) == false then
        local showFlag = mechaGameVoApi:checkShowShopRed()
        self.shopRed:setVisible(showFlag == true)
    end
end

-- 当前所在的是不是自己的领地
function mechaGameMainDialog:checkIsSelf()
    local isSelf = true
    if self.curUid and G_checkIsSameNumber(self.curUid, self.selfUid) == false then
        isSelf = false
    end
    return isSelf
end

function mechaGameMainDialog:pullDomainData(isPushFlag)
    self.refreshTicker = 0

    local function refreshData(sData)
        if G_checkCanRrefreshAfterRequest(self) == false then
            do return end
        end

        if sData and sData.data.reward and next(sData.data.reward) ~= nil then
            local rData = {sData.data.reward}
            if sData.data.extraReward and next(sData.data.extraReward) then
                table.insert(rData, sData.data.extraReward)
            end
            if sData.data.acReward and next(sData.data.acReward) then
                table.insert(rData, sData.data.acReward)
            end

            table.insert(self.showRewardArr, rData)
            self:showRewardTips()
        end

        local isSelf = self:checkIsSelf()

        local function refreshFunc()
            eventDispatcher:dispatchEvent("mechaGame.res.sync")
            self:updateUI(isSelf, true) -- 定时刷新领地的数据
        end

        -- 如果是在别人领地的话刷新一下这个领地的数据
        if isSelf == false then
            local function refreshCall()
                refreshFunc()
            end
            mechaGameVoApi:getResDetail(self.curUid, refreshCall)
        else
            refreshFunc()
        end
    end
    if isPushFlag == true then
        mechaGameVoApi:requestInit(refreshData)
    else
        refreshData()     
    end
end