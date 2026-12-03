acWnxpTab2 = {}

function acWnxpTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acWnxpTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acWnxpTab2:initTableView()
    local vo = acWnxpVoApi:getAcVo()
    self.tvLen=#vo.acCfg.rechargeList

    local appear
    if vo.appear and vo.appear > 1 then
        appear = vo.appear
        if vo.appear == 4 or vo.appear == 6 or  vo.appear == 7 then
            appear = 3
        end
    end
    
    local rechargeValueLb = GetTTFLabelWrap(getlocal("ac_wnxp_rechargeValue",{vo.gems}),G_getLS(20,18),CCSizeMake(G_VisibleSizeWidth - 60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

    local descStr
    if appear and appear > 1 then
        descStr = getlocal("ac_wnxp_recharge_desc_v"..appear)
    else
        descStr = getlocal("ac_wnxp_recharge_desc")
    end
    local rechargeDescLb = GetTTFLabelWrap(descStr,G_getLS(20,18),CCSizeMake(G_VisibleSizeWidth - 60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

    local topBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_topBg.png",CCRect(45, 30, 10, 10),function ( ) end)
    topBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,30+rechargeValueLb:getContentSize().height+rechargeDescLb:getContentSize().height))
    topBgSp:setAnchorPoint(ccp(0.5,1))
    topBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160)
    self.bgLayer:addChild(topBgSp)

    -- 充值
    rechargeValueLb:setAnchorPoint(ccp(0,1))
    rechargeValueLb:setPosition(10,topBgSp:getContentSize().height-10)
    topBgSp:addChild(rechargeValueLb)

    rechargeDescLb:setAnchorPoint(ccp(0,1))
    rechargeDescLb:setPosition(10,rechargeValueLb:getPositionY() -  rechargeValueLb:getContentSize().height-10)
    topBgSp:addChild(rechargeDescLb)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth,topBgSp:getPositionY() - topBgSp:getContentSize().height -20), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 20)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acWnxpTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, G_getLS(155,160))
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        self:initCell(cell,idx)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acWnxpTab2:initCell(cell,idx)
    local vo=acWnxpVoApi:getAcVo()
    if vo and vo.acCfg then
        local info=vo.acCfg.rechargeList[idx+1]
        local itemTb=FormatItem(info.r,nil,true)
        local hadReward = false--是否已领取奖励
        if vo.rechargeTb and vo.rechargeTb[info.index] and vo.rechargeTb[info.index] == 1 then 
            hadReward = true
        end

        local fontSize = G_getLS(20,18)
        local cellW=G_VisibleSizeWidth-40
        local cellH=G_getLS(155,160)-6
        local backSprie = G_addScale9Sp(cell, ccp(G_VisibleSizeWidth*0.5,0), "ac_jtczyl_cell.png", CCRect(350,152,1,1), CCSizeMake(cellW, cellH),{anchorCcp=ccp(0.5, 0)})

        local taskLb=GetTTFLabel(getlocal("ac_wnxp_rechargeTask",{FormatNumber(info.rechargeNum)}),fontSize)
        if taskLb:getContentSize().width > cellW - 20 then
            taskLb=GetTTFLabelWrap(getlocal("ac_wnxp_rechargeTask",{FormatNumber(info.rechargeNum)}),fontSize,CCSizeMake(cellW - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        end
        taskLb:setAnchorPoint(ccp(0, 0.5))
        taskLb:setPosition(ccp(10, cellH - 16))
        backSprie:addChild(taskLb)

        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        local iconW = 90
        local index = 0
        for k,v in pairs(itemTb) do
            if v then
                local icon,iconScale=G_getItemIcon(v,(iconW-10),true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(10+iconW * index,(cellH-32)*0.5)
                backSprie:addChild(icon)
                index = index + 1
            end
        end

        local getW = cellW - taskLb:getPositionX() - taskLb:getContentSize().width - 15
        local getY = taskLb:getPositionY() + taskLb:getContentSize().height * 0.5
        if getW < 200 then
            getW = cellW - 10 - index * iconW - 10
            getY = cellH - 40
        end

        local appear
        if vo.appear and vo.appear > 1 then
            appear = vo.appear
            if vo.appear == 4 or vo.appear == 6 or  vo.appear == 7 then
                appear = 3
            end
        end

        local getStr
        if appear and appear > 1 then
            getStr =  getlocal("ac_wnxp_progress_v"..appear,{"+"..info.scoreGet})
        else
            getStr = getlocal("ac_wnxp_progress",{"+"..info.scoreGet})
        end
        local getLb=GetTTFLabelWrap(getStr,fontSize-2,CCSizeMake(getW,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
        getLb:setAnchorPoint(ccp(1,1))
        getLb:setPosition(cellW-10,getY)
        backSprie:addChild(getLb)
        
        if hadReward == true then
            local finishedLb = GetTTFLabelWrap(getlocal("activity_jinjiezhuangbei_2"),fontSize,CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            finishedLb:setAnchorPoint(ccp(0.5,0.5))
            finishedLb:setPosition(cellW-70,cellH*0.5)
            backSprie:addChild(finishedLb)
            finishedLb:setColor(G_ColorYellow2)
        else
            local function btnFun()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if vo.gems >= info.rechargeNum then
                        --领取奖励
                        local function getHandler(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if sData.data and sData.data.wnxp then
                                    acWnxpVoApi:updateData(sData.data.wnxp)
                                    if sData.data.wnxp.reward then
                                        local reward=FormatItem(sData.data.wnxp.reward)
                                        for k,v in pairs(reward) do
                                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                                        end
                                        G_showRewardTip(reward,true)
                                    end
                                    if sData.data.wnxp.sget and sData.data.wnxp.sget > 0 then
                                        local tipStr
                                        if appear and appear > 1 then
                                            tipStr = getlocal("ac_wnxp_task_getSuccessTip_v"..appear,{sData.data.wnxp.sget})
                                        else
                                            tipStr = getlocal("ac_wnxp_task_getSuccessTip",{sData.data.wnxp.sget})
                                        end
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
                                    end
                                    self:updateUI()
                                end
                            end
                        end
                        socketHelper:wnxp_getReward(3,info.index,nil,nil,getHandler)
                    else
                        --前往
                        G_goToDialog("gl",3,true)
                    end
                end
            end
            local btnItem
            if vo.gems >= info.rechargeNum then
                btnItem = GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",btnFun,nil,getlocal("daily_scene_get"),fontSize)
            else
                btnItem = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",btnFun,nil,getlocal("activity_heartOfIron_goto"),fontSize)
            end
            btnItem:setAnchorPoint(ccp(0.5,0.5))
            local btnMenu=CCMenu:createWithItem(btnItem)
            btnMenu:setPosition(cellW - 100,cellH*0.5-20)
            btnMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(btnMenu)
        end
    end
end

function acWnxpTab2:updateUI()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acWnxpTab2:dispose()
    self.layerNum = nil
    self.parent = nil
    self.tv = nil
    self.tvLen = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
