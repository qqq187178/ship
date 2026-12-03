-- 每日任务
acTzjhDailyTaskSD=newSmallDialog:new()

function acTzjhDailyTaskSD:new(callFunc)
	local nc = {
    }
    setmetatable(nc, self)

    nc.callFunc = callFunc

	self.__index=self
	return nc
end

function acTzjhDailyTaskSD:disposeOther()
    base:removeFromNeedRefresh(self)
end

function acTzjhDailyTaskSD:initContent()
    -- 钻石够买
    local titleBg1 = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-67), "ac_tzjh_titleBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    local title1 = G_addWrapLb(titleBg1, getCenterPoint(titleBg1), getlocal("buyGemsTiTle"), G_getLS(20,18), G_getW(titleBg1), {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})
    self:refreshBuyNode()

    -- 任务获取
    local titleBg2 = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-273), "ac_tzjh_titleBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    local title2 = G_addWrapLb(titleBg2, getCenterPoint(titleBg2), getlocal("ac_tzjh_task"), G_getLS(20,18), G_getW(titleBg2), {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})

    local leftTime = G_getWeeTs(base.serverTime + 86400) - base.serverTime
    self.timeLeftLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-310), getlocal("ac_hdsg_taskLeftTime",{GetTimeStrForFleetSlot(leftTime)}), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    local timeBg = G_addScale9Sp(self.timeLeftLb, ccp(G_getW(self.timeLeftLb)/2, G_getH(self.timeLeftLb)/2), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, 40), {anchorCcp=ccp(0.5,0.5), childNum=-1, layerNum=self.layerNum, touchNum=5})

    local tvY = 20
    local tvH = G_getPy(self.timeLeftLb) - G_getH(self.timeLeftLb)/2 - 10 - 20

    self.tData = acTzjhVoApi:getTaskList()
    self.tvNum = #self.tData
    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv)

    base:addNeedRefresh(self)
end


function acTzjhDailyTaskSD:eventHandler(handler, fn, idx, cel)
    local cellHeight = 150
    local cellW = self.dialogWidth
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(cellW, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local tCfg = self.tData[idx + 1]
        local tIndex = tCfg.i
        local needSch = tCfg.v
        local curSch = tCfg.curSch
        local isGot = tCfg.isGot

        -- 背景
        local tBg = G_addScale9Sp(cell, ccp(cellW/2, cellHeight/2), "newUI_bkg1.png", CCRect(19, 19, 2, 2), CCSizeMake(cellW-20, cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=0})
        -- 标题
        local titleBg = G_addSp(tBg, ccp(0, G_getH(tBg)), "newUI_taskTitleBg.png", {anchorCcp=ccp(0,1), childNum=0})

        if curSch > needSch then
            curSch = needSch
        end
        -- 任务描述
        local taskNameLb = G_addWrapLb(titleBg, ccp(15, G_getH(titleBg)/2), getlocal("activity_chunjiepansheng_da_title", {curSch, needSch}), G_getLS(20,16), G_getW(tBg)-40, {anchorCcp=ccp(0, 0.5),lbType="left", lbTypeV="center", childNum=2})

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

            if acTzjhVoApi:checkTaskCanReward(tIndex) == true then -- 领奖
                local function reqCallFunc()
                    self:refreshTv()
                    self:refreshBuyNode()

                    if self.callFunc then
                        self.callFunc()
                    end
                end
                acTzjhVoApi:requestTaskRwd(reqCallFunc)
            else
                local layerNum = self.layerNum+1
                self:closeNew()
                G_goToDialog("da", layerNum, true)
            end
        end
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnPic = "newUI_btn5.png"
        local btnEnabled = true
        if isGot == 1 then
            btnStr = getlocal("activity_hadReward")
            btnEnabled = false
        elseif curSch >= needSch then
            btnStr = getlocal("daily_scene_get")
            btnPic = "newUI_btn6.png"
        end
        local btnGet = G_addBtn(tBg, self.layerNum, ccp(G_getW(tBg)-10, 55), btnStr, btnPic, btnPic, getFunc, {anchorCcp=ccp(1, 0.5), childNum=1, touchNum=4,fsize = G_getLS(20,16)/0.85, scale=0.85})
        btnGet:setEnabled(btnEnabled)

        -- 任务奖励展示
        local rewrdInfo = FormatItem(tCfg.r, nil, true)
        local iconSize = 80
        local iconInterval = 10
        local rewardIconY = 20 + iconSize/2
        local iconBeginX = 15
        for k, v in pairs(rewrdInfo) do
            G_addItem(tBg, self.layerNum, ccp(iconBeginX + (k-1)*(iconSize + iconInterval), rewardIconY), iconSize, v, {anchorCcp=ccp(0,0.5),touchNum=3,childNum=2,isShowNum=true})
        end 
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function acTzjhDailyTaskSD:refreshBuyNode()
    if self ~= nil and self.buyNode ~= nil then
        self.buyNode:stopAllActions()
		self.buyNode:removeFromParentAndCleanup(true)
		self.buyNode = nil
	end
    local buyNode = CCNode:create()
    buyNode:setAnchorPoint(ccp(0, 0))
    buyNode:setPosition(ccp(0, self.dialogHeight-245))
    buyNode:setContentSize(CCSizeMake(self.dialogWidth, 160))
    self.bgLayer:addChild(buyNode, 1)

    local cfg = acTzjhVoApi:getAcCfg()
    local vo = acTzjhVoApi:getAcVo()

    local bg = G_addSp(buyNode, ccp(self.dialogWidth/2, 0), "ac_tzjh_gemBg.png", {touchNum=5, anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, childNum=1})

    -- 图标
    local prop = FormatItem(cfg.suProp)[1]
    local icon = G_addItem(bg, self.layerNum, ccp(80, 87), 100, prop, {anchorCcp=ccp(0.5,0.5), touchNum=6})

    -- 拥有数量
    local ownNum = vo[prop.key] or 0
    G_addLb(bg, ccp(G_getPx(icon), 20), getlocal("shipformation_get_prop_num", {ownNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1,fColor=ccc3(227, 139, 105)})

    -- 购买按钮
    local left, max = acTzjhVoApi:getDailyGiftLeftNum() -- 限购数量
    local cost = cfg.suGem
    local btnX = G_getW(bg)-95
    local function buyFunc()

        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local leftNum, maxNum = acTzjhVoApi:getDailyGiftLeftNum()
        if leftNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acXygj_dailyGiftPrompt1"),28)
            do return end
        end
        local function sureToBuy(selectNum)
            local needGem=cost*selectNum-playerVoApi:getGems()
            if needGem > 0 then
                GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,cost*selectNum)
                do return end
            else
                local function requestCallBack()
                    playerVoApi:setGems(playerVoApi:getGems()-cost*selectNum)
                    if self.callFunc then
                        self.callFunc()
                    end
                    self:refreshBuyNode()
                end
                acTzjhVoApi:requestDailyGiftBuy(requestCallBack,selectNum)
            end
        end
        local params = {} -- newSmall的基础参数
        params.layerNum = self.layerNum + 1
        params.titleStr = " "
        params.width = 540
        params.height = 500
        params.jpgBg = true

        params.dataTb = {} -- newSmall的特殊处理参数
        params.dataTb.selectCallBack = sureToBuy
        params.dataTb.item = prop
        params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
        params.dataTb.selectMax = leftNum

        params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
        params.dataTb.costItem = { pic = "IconGold.png", num = cost}
        G_showSelectNumNewSD(params)
    end

    local buyBtn = G_addBtn(bg,self.layerNum,ccp(btnX, G_getH(bg)/2),getlocal("buy"),"acTzjh_btn5.png","acTzjh_btn5.png",buyFunc,{anchorCcp=ccp(0.5,0.5),touchNum=6, scale=0.8, fsize=20/0.8})
    -- 价格
    local costY = 115
    G_addSp(bg, ccp(btnX, costY), "IconGold.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1})
    local costLb = G_addLb(bg, ccp(btnX + 5, costY), cost, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5),childNum=1})

    G_addLb(bg, ccp(btnX, 40), getlocal("ac_xssh_acLimit", {left, max}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1})
    
    if playerVoApi:getGems() < cost or left <= 0 then
        buyBtn:setEnabled(false)
        if playerVoApi:getGems() < cost then
            costLb:setColor(G_ColorRed)
        end
    end

    self.buyNode = buyNode
end

function acTzjhDailyTaskSD:refreshTv()
    if self:checkLayerValid() == false then
        do return end
    end
    self.pauseTick = true
    self.tData = acTzjhVoApi:getTaskList()
    self.tvNum = #self.tData
    self.tv:reloadData()
    self.pauseTick = false
end

function acTzjhDailyTaskSD:tick()
    if self:checkLayerValid() == false then
        do return end
    end

    if self.pauseTick == true then
        do return end
    end

    if G_isNull(self.timeLeftLb) == false then
        local leftTime = G_getWeeTs(base.serverTime + 86400) - base.serverTime
        if leftTime < 0 then
            self:refreshTv()
        else
            self.timeLeftLb:setString(getlocal("ac_hdsg_taskLeftTime",{GetTimeStrForFleetSlot(leftTime)}))
        end
    end

end

function acTzjhDailyTaskSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
end
