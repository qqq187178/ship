-- 装扮宝库 任务展示弹板
acZbbkTaskSD=newSmallDialog:new()

function acZbbkTaskSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acZbbkTaskSD:initContent()
    self.confirmCallFun = self.dataTb.confirmFun

    -- 背景
    local bgY = 20
    local bgH = self.dialogHeight-50-bgY
    G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, bgY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, bgH), {anchorCcp=ccp(0.5, 0), childNum=1, opacity=0})

    -- 奖励选择部分
	self.cellHight = 140
    self.taskList = acZbbkVoApi:getAllTaskInfo()
    
    -- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, bgH - 20),nil)
    self.tv1:setPosition(ccp(0, bgY + 10))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(self.tv1,1)

    
    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, bgY+bgH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, bgY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end

function acZbbkTaskSD:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.taskList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth, self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local tIndex = idx + 1

        -- {type=taskType, limitNum=limitNum, value=value, price=price, r=reward, index=i, sch=taskSch, buyNum=buyNum}
        local taskData = self.taskList[tIndex]
        -- 背景
        local backSprite = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHight), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-10, self.cellHight-5), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
        -- G_addSp(backSprite, ccp(G_getW(backSprite),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=1})
        local bkgW=G_getW(backSprite)
        local bkgH=G_getH(backSprite)
        local taskTitleBkg = G_addSp(backSprite, ccp(2, bkgH-3), "newUI_taskTitleBg.png", {anchorCcp=ccp(0, 1), childNum=2})
    
        local bkgW=backSprite:getContentSize().width
        local bkgH=backSprite:getContentSize().height
        
        -- 任务名字
        local taskName
        if taskData.type == "lc" then
            taskName=G_getTaskName(taskData.type,{taskData.sch,taskData.value})
        elseif taskData.type == "zbbk" then
            taskName=getlocal("ac_zbbk_lbGift", {taskData.limitNum-taskData.buyNum, taskData.limitNum})
        end
        local taskNameLb = G_addWrapLb(taskTitleBkg, ccp(15, G_getH(taskTitleBkg)/2), taskName, G_getLS(20, 18), G_getW(backSprite)-20, {anchorCcp=ccp(0, 0.5),lbType="left"})
    
        -- 奖励图标
        local award = taskData.r
        local icon, iconScale = G_getItemIcon(award, 80, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(15, 15))
        backSprite:addChild(icon)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)

        -- 按钮
        local taskStatus,canGetRTime = acZbbkVoApi:getTaskAwardState(taskData.index) -- 0 未完成 1 可领取但是没领取 2 完成了
        local btnStr = ""
        local btnPic, btnPicDown = "newUI_btn5.png", "newUI_btn5.png"
        if taskStatus == 1 then -- 领取
            btnPic, btnPicDown = "newUI_btn6.png", "newUI_btn6.png"
            btnStr = getlocal("ac_redbagback_lb5", {canGetRTime})
        elseif taskStatus == 2 and taskData.type == "zbbk" then -- 售罄
            btnStr = getlocal("soldOut")
        elseif taskStatus == 0 then
            if taskData.type == "zbbk" then -- 购买
                btnStr = getlocal("buy")
            else -- 前往
                btnStr = getlocal("activity_heartOfIron_goto")
            end
        end

        local btnPosX = G_getW(backSprite) - 92
        local btnPosY = 55

        local ownGem = playerVoApi:getGems()

        local function btnHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if taskStatus == 0 then
                if taskData.type == "zbbk" then -- 购买

                    -- 选择数量的弹板
                    local maxBuyNum = math.min(taskData.limitNum-taskData.buyNum, math.floor(ownGem/taskData.price))
                    self:selectBuyNum(maxBuyNum, award, taskData.price)

                else -- 前往
                    G_goToDialog(taskData.type, self.layerNum + 1, true)
                    self:close()
                end          
            elseif taskStatus == 1 then -- 领奖
                local function refreshFunc()
                    self:updateUI()
                end
                acZbbkVoApi:getTaskReward(canGetRTime, refreshFunc)
            end
        end
        local btnGet = G_addBtn(backSprite, self.layerNum, ccp(btnPosX, btnPosY), btnStr, btnPic, btnPicDown, btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=1})

        if taskData.type == "zbbk" then -- 钻石消耗展示
            -- 消耗展示
            local nodeW = 0
            local iconSize = 40
            local itemNode = CCNode:create()
            itemNode:setAnchorPoint(ccp(0.5,0.5))
            btnGet:addChild(itemNode, 3)

            G_addSp(itemNode, ccp(nodeW, 0), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=1})
            nodeW = nodeW + iconSize

            -- 消耗钻石数量
            local costNum = acZbbkVoApi:getAcCfg("price")
            local costNumLb = G_addLb(itemNode, ccp(iconSize, 0), taskData.price, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            nodeW = nodeW + G_getW(costNumLb)
            
            if ownGem < costNum then -- 钻石不够
                costNumLb:setColor(G_ColorRed)
                btnGet:setEnabled(false)
            end

            itemNode:setContentSize(CCSizeMake(nodeW,1))
            itemNode:setPosition(ccp(G_getW(btnGet)/2, 70))

            if taskStatus == 2 then -- 售罄
                btnGet:setEnabled(false)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

-- 选择购买数量
function acZbbkTaskSD:selectBuyNum(maxBuyNum, item, eachCost)
    local function selectCallBack(selectNum)
        local totalCost = selectNum*eachCost
        -- 购买回调
        local function buyCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                -- 刷新钻石数量
                playerVoApi:setGems(playerVoApi:getGems()-totalCost)
                
                -- 刷新界面
                self:updateUI()
            end
        end
        
        -- 确认购买
        local function confirmBuy()
            acZbbkVoApi:buyProp(selectNum, buyCallBack)
        end
        G_checkGem(totalCost,getlocal("acYcy_buyGiftPrompt",{totalCost, selectNum*item.num, item.name}),self.layerNum,confirmBuy)
    end

    local params = {} -- newSmall的基础参数
    params.layerNum = self.layerNum + 1
    params.titleStr = getlocal("buy")
    params.width = 540
    params.height = 450
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = selectCallBack
    params.dataTb.item = item
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxBuyNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    params.dataTb.costItem = { pic = "IconGold.png", num = eachCost, scale = 1}
    G_showSelectNumNewSD(params)
end

function acZbbkTaskSD:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        if self.tv1 and tolua.cast(self.tv1, "LuaCCTableView") then
            self.taskList = acZbbkVoApi:getAllTaskInfo()

            local recordPoint = self.tv1:getRecordPoint()
            self.tv1:reloadData()
            self.tv1:recoverToRecordPoint(recordPoint)
        end
    end
end

function acZbbkTaskSD:dispose()
    if self.confirmCallFun then
        self.confirmCallFun()
    end
    self.layerNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end