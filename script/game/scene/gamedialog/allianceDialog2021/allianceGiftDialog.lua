-- 军团礼包
allianceGiftDialog=commonDialog:new()

function allianceGiftDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.giftList = {}
    self.timeTb = {} -- lb, 结束时间, btn, btnLb
    self.cellList = {}
    self.cellContentList = {}

    G_ap("public/acNewUI")
    G_ap("public/allianceGiftImages/allianceGiftImages")
    G_ap("public/defenceEnemy/defenceEnemyImage")
    
    return nc
end

function allianceGiftDialog:initTableView()
    self.panelLineBg:setVisible(false)
    local sy = G_SH - 80
    local tvHeight = sy - self.bannerHeight - self.botHeight - 20

    self.noDataLb = G_addLb(self.bgLayer, ccp(G_SW/2, self.botHeight + tvHeight/2), getlocal("alliance_gift_lb2"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
    self.noDataLb:setVisible(false)


    local function callFun()
        self.giftList = self:getGiftList()
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvHeight),nil)
        self.bgLayer:addChild(self.tv, 2)
        self.tv:setPosition(ccp(0, self.botHeight + 5))
        self.tv:setAnchorPoint(ccp(0, 0))
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setMaxDisToBottomOrTop(120)

        self.noDataLb:setVisible(#self.giftList <= 0)

        self:updateSelect()
    end
  
    -- 每页的数据量
    self.onePageCount = allianceGiftVoApi:getOnePageNum()
    local curGifts = self:getGiftList()
    self.pageN = math.max(math.ceil(#curGifts/self.onePageCount) - 1, 0) -- 当前是第几页
    -- 拉取军团礼包数据
    self:refreshGiftList(self.pageN, callFun)
  
end

-- 刷新数据
function allianceGiftDialog:refreshGiftList(pageN, callFun)
    local function realSwitchSubTab(data)
        if self:checkCanRefresh() == true then
            if callFun then
                callFun(data)
            end
        end
    end

    allianceGiftVoApi:initData(pageN, realSwitchSubTab)
end

function allianceGiftDialog:getGiftList()
    return allianceGiftVoApi:getGiftList()
end

function allianceGiftDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local num=SizeOfTable(self.giftList)
		local hasMore=allianceGiftVoApi:hasMoreGift()
		if hasMore then
			num=num+1
		end
		return num
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, 140)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()


        local hasMore=allianceGiftVoApi:hasMoreGift()
		local num=SizeOfTable(self.giftList)
        local cellHeight = 140


		local backSprie
		if hasMore and idx==num then
            local function getMore(hd,fn,idx)
                self.pageN = self.pageN + 1
                local function getCallBack(data)
                    -- 界面刷新
                    self.giftList = self:getGiftList()
                    local newNum = SizeOfTable(self.giftList)
					local diffNum=newNum-num
					local nextHasMore=allianceGiftVoApi:hasMoreGift()
					if nextHasMore then
						diffNum=diffNum+1
					end
					local recordPoint = self.tv:getRecordPoint()
					self.tv:reloadData()
					recordPoint.y=-(diffNum-1)*cellHeight+recordPoint.y
					self.tv:recoverToRecordPoint(recordPoint)

                end

                local hasMore=allianceGiftVoApi:hasMoreGift()
                if hasMore and tostring(idx)==tostring(num) then
                    self:refreshGiftList(self.pageN, getCallBack)
                end

            end

            local backSprite = G_addScale9Sp(cell, ccp(G_SW/2, cellHeight), "ItemBtnMore.png", CCRect(20, 20, 10, 10), CCSizeMake(G_SW, cellHeight - 10), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=2, callFun=getMore, layerNum=self.layerNum})
            backSprite:setTag(idx)
            local moreLabel = G_addLb(backSprite, getCenterPoint(backSprite), getlocal("alliance_gift_lb6", {self.onePageCount}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
			return cell
		end

        local cellIndex = idx + 1
        local gift = self.giftList[cellIndex]
        local gIndex = gift.index -- 唯一id

        local cellContentSp = self:initGiftCell(cell, idx)
        self.cellContentList[cellIndex] = cellContentSp
        self.cellList[cellIndex] = cell

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
     
    end
end

function allianceGiftDialog:initGiftCell(cell, idx)
    local bgWidth = G_SW - 20
    local cellHeight = 140
    local cellIndex = idx + 1

    local gift = self.giftList[cellIndex]
    local gIndex = gift.index -- 唯一id
    local hasGot = gift.s -- 是否领取
    local et = gift.deadline -- 到期时间
    local reward = gift.reward or {} -- 奖励
    local buyerUid = gift.buyerUid -- 购买者uid
    local hide = gift.isHide -- 是否隐藏购买者信息
    local purchaserName = G_getShowNameForGm(buyerUid, gift.nickname) -- 购买者
    local gid = gift.gid

    local isOver = base.serverTime > et
    local giftCfg = allianceGiftVoApi:getGiftCfg(gid)
    local iconX = 15
    local iconSize = 100
    local fontSize = G_getLS(20, 18)
    local lbX = iconX + iconSize + 20
    local tickData
    local exp = giftCfg.getExp -- 获得经验值

    -- 背景
    local backSprite = G_addScale9Sp(cell, ccp(G_SW/2, cellHeight), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(bgWidth, cellHeight - 10), {anchorCcp=ccp(0.5, 1)})
    local bgH = G_getH(backSprite)

    -- 礼物图标
    local giftSp, iconScale
    local rewardTb = FormatItem(reward)
    if hasGot == 1 and SizeOfTable(rewardTb) > 0 then -- 道具图标
        giftSp, iconScale = G_getItemIcon(rewardTb[1], iconSize, true, self.layerNum)
        if rewardTb[1].type == "p" then
            G_showPropDetail2(rewardTb[1].key, giftSp, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
        end

        local numLabel = GetTTFLabel("x"..FormatNumber(rewardTb[1].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(giftSp:getContentSize().width - 10, 5)
        giftSp:addChild(numLabel, 1)
    else
        -- 箱子背景框
        local bgTb = {
            "writeBg.png", -- 灰色
            "greenBg.png", -- 绿色
            "blueBg.png", -- 蓝色
            "purpleBg.png", -- 紫色
            "orangeBg.png", -- 橙色
            "redBg.png", -- 红色
        }

        local function touchFunc()

        end
        local giftSpStr = allianceGiftVoApi:getGiftBoxIcon(gid)

        giftSp = LuaCCSprite:createWithSpriteFrameName(giftSpStr,touchFunc)
        giftSp:setScale(iconSize/G_getW(giftSp))

        --G_addSp(backSprite, ccp(iconX + iconSize/2, bgH/2), bgTb[giftCfg.quality], {scale=1, anchorCcp=ccp(0.5, 0.5), childNum=1})
    end
    if giftSp then
        giftSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        giftSp:setAnchorPoint(ccp(0, 0.5))
        giftSp:setPosition(ccp(iconX, bgH/2))
        backSprite:addChild(giftSp, 2)
    end

    -- 名字
    local giftNameStr = getlocal("alliance_gift_name_"..giftCfg.quality)
    if giftCfg.activeType=="hylb" then
        giftNameStr = getlocal("alliance_gift_name2_"..giftCfg.quality)
    end
    local giftNameLb = G_addLb(backSprite, ccp(lbX, bgH/2 + iconSize/2), giftNameStr, fontSize, {anchorCcp=ccp(0, 1), childNum=1})
    giftNameLb:setColor(G_subTitleColor)

    -- 获得经验 || 过期时间
    local iconY = bgH/2
    if hasGot == 1 then -- 领过了，显示获得的经验值
        local iconScale = 0.35
        local expIcon = G_addSp(backSprite, ccp(lbX, iconY), "allianceGift_expIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1, scale=iconScale})
        local expLb = G_addLb(backSprite, ccp(lbX + G_getW(expIcon) * iconScale, iconY), "+"..FormatNumber(exp), fontSize, {anchorCcp=ccp(0, 0.5), childNum=1})

    else
        local timeStr = ""
        local timeLb = G_addLb(backSprite, ccp(lbX, iconY), "", fontSize, {anchorCcp=ccp(0, 0.5), childNum=1})
        if isOver == true then -- 已经过期的
            timeStr = getlocal("ac_qhpd_lb8")
        else -- 能领的，显示倒计时
            local leftTime = et - base.serverTime
            timeStr = getlocal("alliance_gift_lb5", {G_getTimeStr(leftTime)})
        end
        timeLb:setString(timeStr)
        tickData = {lb = timeLb, et = et}
    end

    -- 购买者描述
    local purchaserDesc
    if giftCfg.activeType=="hylb" then
        purchaserDesc = purchaserName
    else
        local showNameStr = allianceGiftVoApi:getGiftName(giftCfg.activeType, giftCfg.activeVer)
        purchaserDesc = getlocal("alliance_gift_lb4",{showNameStr})
        if hide == 0 and purchaserName ~= nil then -- 不隐藏
            purchaserDesc = getlocal("alliance_gift_lb3",{purchaserName, showNameStr})
        end
    end
    local purchaserNameLb = G_addWrapLb(backSprite, ccp(lbX, bgH/2 - iconSize/2 - 5), purchaserDesc, fontSize, bgWidth-lbX-10, {anchorCcp=ccp(0, 0), lbType="left", childNum=1})
    -- 领取按钮
    local btnStr = getlocal("daily_scene_get")
    local btnEnabled = true
    if hasGot == 1 then -- 已领取
        btnStr = getlocal("activity_hadReward")
        btnEnabled = false
    else -- 已过期
        if isOver == true then
            btnStr = getlocal("ac_qhpd_lb8")
            btnEnabled = false
        end
    end

    local function getGiftFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function callFunc(fn,data)
            local originList = allianceGiftVoApi:getOriginGiftList()
            for k, v in pairs(self.giftList) do
                for k1, v1 in pairs(originList) do
                    if v.index == v1.index then
                        self.giftList[k] = v1
                    end
                end
            end

            -- 刷新界面
            self:updateTop()
            self:refreshCell(idx)

            local recordPoint = self.tv:getRecordPoint()
            if cellIndex > 1 then
                recordPoint.y = recordPoint.y + cellHeight
            end
            self.tv:recoverToRecordPoint(recordPoint)
        end
        allianceGiftVoApi:getGiftReward(gIndex, callFunc)
    end

    local btnPosX = G_getLS(bgWidth - 90, bgWidth - 65) 
    local btnPosY = G_getLS(bgH/2, bgH/2 + 10)
    local btnW = G_getLS(150, 120)
    local btnItem
    local btnPic,btnDownPic = "allianceGift_btnGet.png", "allianceGift_btnGet.png"
    btnItem = GetButtonItem(btnPic, btnDownPic, btnDownPic, getGiftFunc, nil, " ", G_getLS(22,18))
    btnItem:setEnabled(btnEnabled)
    btnItem:setScaleX(btnW/G_getW(btnItem))
    btnItem:setScaleY(50/G_getH(btnItem))

    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(btnPosX, btnPosY))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3);
    backSprite:addChild(btnMenu)
    
    local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(btnPosX, btnPosY)
    backSprite:addChild(btnLabel, 1)

    if tickData then
        tickData.btn = btnItem
        tickData.btnLb = btnLabel
    end

    if gIndex then
        self.timeTb[gIndex] = tickData
    end
    return backSprite
end

-- 一键领取
function allianceGiftDialog:drawAllHandler()

    local function callFunc(fn,data)
        if self:checkCanRefresh() == true then
            self:updateUI()
        end
    end
    allianceGiftVoApi:getGiftReward(nil, callFunc, true)
end

-- 删除已领取的记录
function allianceGiftDialog:deleteLog()

    local function callFunc(fn,data)
        if self:checkCanRefresh() == true then
            -- self.giftList = self:getGiftList()

            local tempTb = {}
            for i = 1, #self.giftList do
                if self.giftList[i] and self.giftList[i].s ~= 1 then
                    table.insert(tempTb, self.giftList[i])
                end
            end

            self.giftList = tempTb
            allianceGiftVoApi:resetGiftList(tempTb)

            if self.noDataLb then
                self.noDataLb:setVisible(SizeOfTable(self.giftList) <= 0)
            end

            self.pageN = math.ceil(#self.giftList/self.onePageCount)
            if self.tv ~= nil then
                self.tv:reloadData()
            end
        end
    end
    allianceGiftVoApi:deleteGetLog(callFunc)
end

function allianceGiftDialog:tick()
    for i = 1, #self.giftList do
        local gIndex = self.giftList[i].index
        if self.timeTb[gIndex] then
            local data = self.timeTb[gIndex]
            local timeLb = data.lb
            local et = data.et
            local btn = data.btn
            local btnLb = data.btnLb
            if timeLb and et then
                local timeStr = ""
                local leftTime = et - base.serverTime
                if leftTime <= 0 then
                    timeStr = getlocal("ac_qhpd_lb8")
                    btn:setEnabled(false)
                    btnLb:setString(timeStr)
                else
                    timeStr = getlocal("alliance_gift_lb5", {G_getTimeStr(leftTime)})
                end
                timeLb:setString(timeStr)
            end
        end
    end
end

-- 单独刷新某个cell
function allianceGiftDialog:refreshCell(idx)
    local cellIndex = idx + 1
    for k, v in pairs(self.cellList) do
        if cellIndex == k and self.cellList[cellIndex] and self.cellList[cellIndex] then
            self.cellContentList[cellIndex]:removeFromParentAndCleanup(true)
            local cellContentSp = self:initGiftCell(self.cellList[cellIndex], idx)
            self.cellContentList[cellIndex] = cellContentSp
        end
    end
end
  
function allianceGiftDialog:doUserHandler()
    
    -- 底下领取按钮部分的高度
    self.botHeight = 80
    local sy=G_SH-80
    local fontSize = G_getLS(20, 18)
    local function cellClick(hd,fn,index)

    end
    
    -- banner
    local bkgStr = "public/allianceGiftImages/allianceGift_topBanner.jpg"
    local backSprite = G_addSp_noPlist(self.bgLayer, bkgStr, ccp(G_SW*0.5,sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=4, childNum=1, callFun=cellClick})
    local bgW = G_getW(backSprite)
    local bgH = G_getH(backSprite)
    self.backSprite = backSprite
    self.bannerWidth = bgW
    self.bannerHeight = bgH

    -- 防止点穿
    local function touchBlock()

    end
    local selectTouchSp = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, self.botHeight), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), opacity=0, callFun=touchBlock, layerNum=self.layerNum, touchNum=5, childNum=1} )
    
    -- 下面的背景图
	G_addSp(self.bgLayer, ccp(G_SW/2,0), "ac_newBkg.jpg", {anchorCcp=ccp(0.5,0), childNum=1})

    -- i
    local function touch(tag,object)
        self:openInfo()
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1, 1))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bgW - 10, bgH - 10))
    backSprite:addChild(menuDesc, 2)


    -----------------箱子开始-------------------
    -- 展示的箱子（可以领取的最小等级的箱子 || 所有奖励都领了之后的下一等级即将可领取的箱子）
    local showLv = allianceGiftVoApi:getShowBoxLv()
    local boxCfg = allianceGiftVoApi:getCurBoxCfg(showLv)
    local hasGotLv = allianceGiftVoApi:getHasGotBoxMaxLv() -- 已经领过的宝箱最大等级
    -- 等级箱子图标
    local boxStr = "allianceGift_box"..boxCfg.quality..".png"
    local function getBoxFunc()
        self:getBoxReward()
    end
    self.giftBox = G_addSp(backSprite, ccp(bgW/2, 170), boxStr, {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, childNum=1, callFun=getBoxFunc})

    -- 箱子名字
    local boxNameStr = getlocal("alliance_gift_box_"..boxCfg.quality)
    self.lbLvAndName = G_addLb(backSprite, ccp(bgW/2, 52), G_LV()..showLv.." "..boxNameStr, fontSize, {anchorCcp=ccp(0.5, 0), childNum=1})
    self.lbLvAndName:setColor(G_ColorGreenNew)

    -- 箱子动画
    local effSp = G_addOneEff(backSprite, ccp(bgW/2, 170), 10, "allianceGift_boxEff_",{delay=0.1,isblend=false,anchorCcp=ccp(0.5, 0.5),childNum=2})
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
    -----------------箱子结束-------------------

    ------------------ 进度条处理----------------
    local maxLv = allianceGiftVoApi:getBoxMaxLvCfg()
    self.curBoxLv = allianceGiftVoApi:getGiftLv()
    local curBoxCfg = allianceGiftVoApi:getCurBoxCfg(math.min(self.curBoxLv + 1, maxLv))
    local leftExp = allianceGiftVoApi:getTotalExp()
    -- 进度条
    local barY = 30
    local per=leftExp/curBoxCfg.needExp*100
    AddProgramTimer(backSprite,ccp(bgW/2, barY),9,12," ","allianceGift_proBg.png","allianceGift_pro.png",11,1,1)
    
    local proBg = tolua.cast(backSprite:getChildByTag(11),"CCSprite")

    local expPro = tolua.cast(backSprite:getChildByTag(9),"CCProgressTimer")
    if self.curBoxLv >= maxLv then
        expPro:setPercentage(100)
    end


    local lbPer = tolua.cast(expPro:getChildByTag(12),"CCLabelTTF")
    lbPer:setString(getlocal("ac_qgjz_lb15",{leftExp,curBoxCfg.needExp}))
    if self.curBoxLv >= maxLv then
        lbPer:setString(getlocal("tactical_lvToMax"))
    end
    self.expPro = expPro
    self.expLb = lbPer

    ---------------------进度条结束----------------
    self.boxEffExp = effSp
    local boxCount = math.max(0, self.curBoxLv - hasGotLv)
    self.boxEffExp:setVisible(boxCount > 0)

    -- 经验图标
    local expIcon = G_addSp(backSprite, ccp(bgW/2 - G_getW(proBg)/2 + 10, barY), "allianceGift_expIcon.png", {anchorCcp=ccp(1, 0.5), childNum=1, scale=0.5})

    -- 选择框
    local lbWidth = 100
    local frameX = 25
    local lbY = bgH - 30

    local selectBg = G_addSp(backSprite, ccp(frameX, lbY), "allianceGift_selectBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    self.selectSp = G_addSp(backSprite, ccp(frameX, lbY), "allianceGift_selected.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    self.selectSp:setVisible(false)

    local descLb = G_addLb(backSprite, ccp(frameX + G_getW(selectBg)/2 + 5, lbY), getlocal("alliance_gift_lb1"), fontSize, {anchorCcp=ccp(0,0.5), childNum=1})

    local function selectHandler()
        local flag = allianceGiftVoApi:getHideFlag()
        local hide
        if flag == 0 then -- 展示
            hide = 1
        else -- 隐藏
            hide = 0
        end

        local function refreshFlag()
            self:updateSelect()
        end
        allianceGiftVoApi:setHideFlag(hide, refreshFlag)
    end
    local selectTouchSp = G_addScale9Sp(backSprite, ccp(frameX, lbY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(50, 50), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=selectHandler, layerNum=self.layerNum, touchNum=5, childNum=2} )

    -- 删除按钮
    local function deleteHandler(tag,object)
        if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)
        self:deleteLog()
    end

    self.deleteBtn=GetButtonItem("letterBtnDelete.png","letterBtnDelete_Down.png","letterBtnDelete_Down.png",deleteHandler,0,"", fontSize)
    self.deleteBtn:setAnchorPoint(ccp(0.5, 0.5))
    local menuDelete=CCMenu:createWithItem(self.deleteBtn)
    menuDelete:setPosition(ccp(G_SW*0.25, self.botHeight/2))
    menuDelete:setTouchPriority(-(self.layerNum-1)*20-6)
    if true then
        self.deleteBtn:setEnabled(true)
    else
        self.deleteBtn:setEnabled(false)
    end  
    self.bgLayer:addChild(menuDelete,1) 

    -- 一件领取按钮
    local function drawHandler(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if allianceGiftVoApi:getGiftRewardNum2()<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("no_award_can_draw"),30)
            return
        end
        self:drawAllHandler()
    end

    self.drawBtn=GetButtonItem("newUI_btn14.png","newUI_btn13.png","newUI_btn13.png",drawHandler,0,"", fontSize)
    self.drawBtn:setAnchorPoint(ccp(0.5, 0.5))
    local menuDelete=CCMenu:createWithItem(self.drawBtn)
    menuDelete:setPosition(ccp(G_SW*0.75, self.botHeight/2))
    menuDelete:setTouchPriority(-(self.layerNum-1)*20-6)
  
    self.bgLayer:addChild(menuDelete,1) 
end

function allianceGiftDialog:updateSelect()
    local flag = allianceGiftVoApi:getHideFlag()
    if flag == 1 then -- 隐藏了
        self.selectSp:setVisible(true)
    else
        self.selectSp:setVisible(false)
    end
end

function allianceGiftDialog:updateTop()
    if self == nil then
        do 
            return
        end
    end
    -- 等级
    local hasGotLv = allianceGiftVoApi:getHasGotBoxMaxLv() -- 已经领过的宝箱最大等级
    local showLv = allianceGiftVoApi:getShowBoxLv()
    local boxCfg = allianceGiftVoApi:getCurBoxCfg(showLv) -- 宝箱配置

    -- 宝箱图标
    if self.giftBox ~= nil then
        self.giftBox:removeFromParentAndCleanup(true)
        local boxStr = "allianceGift_box"..boxCfg.quality..".png"

        local function getBoxFunc()
            self:getBoxReward()
        end
        self.giftBox = G_addSp(self.backSprite, ccp(self.bannerWidth/2, 170), boxStr, {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, childNum=1, callFun=getBoxFunc})
    end

    -- 军团宝箱名字
    if self.lbLvAndName then
        local boxNameStr = getlocal("alliance_gift_box_"..boxCfg.quality)
        self.lbLvAndName:setString(G_LV()..showLv.." "..boxNameStr)
    end

    -----------------------------进度条------------------
    local maxLv = allianceGiftVoApi:getBoxMaxLvCfg()
    self.curBoxLv = allianceGiftVoApi:getGiftLv()
    local curBoxCfg = allianceGiftVoApi:getCurBoxCfg(math.min(self.curBoxLv + 1, maxLv))
    local leftExp = allianceGiftVoApi:getTotalExp() -- 剩余的经验值

    -- 进度条
    local per=leftExp/curBoxCfg.needExp*100
    self.expPro:setPercentage(per)
    self.expLb:setString(getlocal("ac_qgjz_lb15",{leftExp,curBoxCfg.needExp}))
    if self.curBoxLv >= maxLv then
        self.expPro:setPercentage(100)
        self.expLb:setString(getlocal("tactical_lvToMax"))
    end

    -- 宝箱特效
    local boxCount = math.max(0, self.curBoxLv - hasGotLv)
    self.boxEffExp:setVisible(boxCount > 0)

    -- 按钮状态
    if self.deleteBtn ~= nil then
        if true then
            self.deleteBtn:setEnabled(true)
        else
            self.deleteBtn:setEnabled(false)
        end
    end

    if self.noDataLb then
        self.noDataLb:setVisible(SizeOfTable(self.giftList) <= 0)
    end
  
end

-- 领取宝箱奖励
function allianceGiftDialog:getBoxReward()
    self.realBoxLv = allianceGiftVoApi:getGiftLv()
    self.maxBoxLv = allianceGiftVoApi:getBoxMaxLvCfg()
    self.hasGotBoxMaxLv = allianceGiftVoApi:getHasGotBoxMaxLv()

    -- 所有宝箱都领完了
    if self.maxBoxLv <= self.hasGotBoxMaxLv then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceWar_lb40"),30)
        do return end
    else
        if self.realBoxLv > self.hasGotBoxMaxLv then -- 有可领取的宝箱奖励
            -- 领下一级奖励
            local lv = self.hasGotBoxMaxLv + 1 -- 等级参数
            local function callFunc(fn,data)
                self:updateTop()
            end
            allianceGiftVoApi:getLvReward(lv, callFunc)
        else -- 能领的都领完了
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceWar_lb40"),30)
            do return end
        end
    end
end
  
function allianceGiftDialog:openInfo()
    local td=smallDialog:new()
    local tabStr = {"\n",getlocal("alliance_gift_info_5"),"\n",getlocal("alliance_gift_info_4"),"\n",getlocal("alliance_gift_info_3"),"\n",getlocal("alliance_gift_info_2"),"\n", getlocal("alliance_gift_info_1"),"\n"}
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(22,18),nil)
    sceneGame:addChild(dialog,self.layerNum+1)
end

function allianceGiftDialog:updateUI(withoutSort)
    if withoutSort == true then
    else
        self.giftList = self:getGiftList()
    end

    self:updateTop()

    if self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function allianceGiftDialog:dispose()
    G_rp("public/acNewUI")
    G_rp("public/allianceGiftImages/allianceGiftImages")
    G_rp("public/defenceEnemy/defenceEnemyImage")
    G_rj("public/allianceGiftImages/allianceGift_topBanner.jpg")

    self.boxEffExp = nil
    self.onePageCount = nil
    self.giftList = {}
    self.pageN = 0
    self.curBoxLv = nil
    self.timeTb = nil
    self.botHeight = nil
    self.giftBox = nil
    self.deleteBtn = nil
    self.drawBtn = nil
    self.backSprite = nil
    self.bannerWidth = nil
    self.bannerHeight = nil
    self=nil
end