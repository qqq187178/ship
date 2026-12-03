-- 进度奖励
acRqxtSchTaskSD=newSmallDialog:new()

function acRqxtSchTaskSD:new(callFunc)
	local nc = {
    }
    setmetatable(nc, self)

    nc.callFunc = callFunc

	self.__index=self
	return nc
end

function acRqxtSchTaskSD:disposeOther()
    base:removeFromNeedRefresh(self)
end

function acRqxtSchTaskSD:initContent()
    local tvY = 20
    local tvH = self.dialogHeight - 50 - tvY

    self.tData = acRqxtVoApi:getTaskList()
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

    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(240, 60, 1, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp = ccp(0, 0),layerNum=self.layerNum,touchNum=6,opacity=0})
    G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp = ccp(0, 1),layerNum=self.layerNum,touchNum=6,opacity=0})
end


function acRqxtSchTaskSD:eventHandler(handler, fn, idx, cel)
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
        local needSch = tCfg.l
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
        local taskNameLb = G_addWrapLb(titleBg, ccp(15, G_getH(titleBg)/2), getlocal("ac_rqxt_lb_taskDesc", {curSch, needSch}), G_getLS(20,16), G_getW(tBg)-40, {anchorCcp=ccp(0, 0.5),lbType="left", lbTypeV="center", childNum=2})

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

            if acRqxtVoApi:checkTaskCanReward(tIndex) == true then -- 领奖
                local function reqCallFunc()
                    self:refreshTv()

                    if self.callFunc then
                        self.callFunc()
                    end
                end
                acRqxtVoApi:takeTaskReward(reqCallFunc)
            else
                self:close()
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
            G_addItem(tBg, self.layerNum, ccp(iconBeginX + (k-1)*(iconSize + iconInterval), rewardIconY), iconSize, v, {anchorCcp=ccp(0,0.5),touchNum=3,childNum=2,showFdj=true,isShowNum=true})
        end 
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function acRqxtSchTaskSD:refreshTv()
    if self:checkLayerValid() == false then
        do return end
    end
    self.tData = acRqxtVoApi:getTaskList()
    self.tvNum = #self.tData
    self.tv:reloadData()
end

function acRqxtSchTaskSD:disposeOther()

end
