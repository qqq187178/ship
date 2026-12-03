-- 异星转换器 页签二：兑换
acYxzhqTab2=commonDialog:new()

function acYxzhqTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    nc.selectTb = {{}, {}, {}, {}} -- {{消耗的的, 获得的}, {消耗的的, 获得的}}
    
    return nc
end


function acYxzhqTab2:dispose()

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acYxzhqTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.transCfg = acYxzhqVoApi:getAcCfg("trans")


    self.botBg = G_addSp_noPlist(self.bgLayer, "public/acSjgl/sjglBkg2.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})

    local sy=G_SH-185

    -- 活动时间
    local vo=acYxzhqVoApi:getAcVo()
    local timeStr1 = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").." "..timeStr1, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 35, sy), 3, "ac_yxzhq_info", {childNum=1, touchNum=7, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}, {rankNeed}}})

    self:initTableView()

    return self.bgLayer
end

function acYxzhqTab2:initTableView()
    local tvY = G_SH-750
    local tvH = G_SH - 255 - tvY
    self.cellHight = 160
    self.tvW = G_SW
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv,1)

    -- 特权按钮
    local function btnFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function callBack() -- 领特权奖励之后的回调
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                self:updateUI()
            end
        end
        acYxzhqVoApi:showPriDialog(self.layerNum+1, callBack)
    end
    local btnPri = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-908), "", "ac_yxzhq_btnPri.png", "ac_yxzhq_btnPri.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=7, childNum=2})
    self.redPoint_pri = G_addSp(btnPri,ccp(G_getW(btnPri)-5, G_getH(btnPri)-5),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=6})
    local flag, rFlag = acYxzhqVoApi:getPriUnlockFlag()
    self.redPoint_pri:setVisible(flag==1 and rFlag == 0)

    -- 剩余指定转换次数
    local ln, total = acYxzhqVoApi:getLeftCollectNum()
    local str = getlocal("ac_xyzhq_lb_leftNum2", {ln, total})
    self.leftNumLb = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-920), str, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=ccc3(227, 139, 105)})

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acYxzhqTab2:eventHandler(handler,fn,idx,cel)

    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.transCfg)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(G_SW, self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconW = 100
        local itemIndex = idx + 1
        local costNodeX, getNodeX = 80, 300
        local ln, total = acYxzhqVoApi:getLeftCollectNum()
        local selectData = self.selectTb[itemIndex] or {}

        -- 背景
        local backSprie = G_addScale9Sp(cell, ccp(G_SW/2, self.cellHight), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, self.cellHight-7), {anchorCcp=ccp(0.5, 1), childNum=1})
        G_addSp(backSprie, ccp(G_getW(backSprie),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=0})

        local bgHeight = G_getH(backSprie)
        local cfg = self.transCfg[itemIndex]
        local poolCost = FormatItem(acYxzhqVoApi:getAcCfg(cfg.choose), nil, true)
        local poolGet = FormatItem(acYxzhqVoApi:getAcCfg(cfg.get), nil, true)

        local costIdx, getIdx = selectData[1], selectData[2]
        local costNode, getNode
        local iconY = bgHeight/2
        local exchangeNum = 0
        
        -- 兑换按钮
        local function clickBtnHandler()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local costProp = poolCost[costIdx]
            local getProp = poolGet[getIdx]

            if costProp.type == getProp.type and costProp.key == getProp.key then
                G_showTipsDialog(getlocal("ac_yxzhq_tips_same"))
                do return end
            end

            local function seleclNumCallback(exchangeNum)
                -- 消耗道具
                G_addPlayerAward(costProp.type,costProp.key,costProp.id,(-1)*costProp.num*exchangeNum)
                
                local function requestCallBack(yxzhqData)
                    self:showRewardPanel(yxzhqData)
                    self:updateUI()
                end
                acYxzhqVoApi:collect(itemIndex, {costIdx, getIdx}, exchangeNum, requestCallBack)
            end

            -- 选择数量弹板
            local function getNumCallBack(numTb)
                local ownNum = numTb[1]

                local eachCost = costProp.num
                local lNum, total = acYxzhqVoApi:getLeftCollectNum()
                if ownNum < eachCost then
                    G_showTipsDialog(getlocal("ac_gpsj_lb8", {costProp.name}))
                    do return end
                end

                if lNum <= 0 then
                    G_showTipsDialog(getlocal("ac_yxzhq_tips_noTime"))
                    do return end
                end
                
                local selectMax = math.min(math.floor(ownNum/eachCost), lNum)
                require "luascript/script/game/scene/gamedialog/activityAndNote/acCskfExchangeSD"
                local td = acCskfExchangeSD:new(seleclNumCallback, costProp, getProp, eachCost)
                local params = {layerNum = self.layerNum+1, titleStr = getlocal("code_gift"), width = 540, height = 512, noTouch = true, selectMax=selectMax, exchangeType="yxzhq", dataTb={}}
                params.btnStr = getlocal("confirm")
                td:init(params)
            end
            G_getModuleNumByItemId({costProp},getNumCallBack)
        end
        local btnExchange = G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-95, iconY), getlocal("code_gift"), "newUI_btn5.png", "newUI_btn5.png", clickBtnHandler, {touchNum=3, childNum=3,anchorCcp=ccp(0.5, 0.5)})

        if costIdx == nil or getIdx == nil or ln <= 0 then
            btnExchange:setEnabled(false)
        end

        local function refrshCostNode()
            if costNode and G_isNull(costNode) == false then
                costNode:removeFromParentAndCleanup(true)
                costNode = nil
            end
            costNode = CCNode:create()
            costNode:setAnchorPoint(ccp(0.5,0.5))
            costNode:setPosition(ccp(costNodeX, iconY))
            costNode:setContentSize(CCSizeMake(1, 1))
            backSprie:addChild(costNode)
            if costIdx then
                local needProp = poolCost[costIdx]
                local needPropItem,tmp,needPropNumLb = G_addItem(costNode, nil, ccp(0, 0), iconW, needProp, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=1})
                G_addSp(costNode, ccp(needPropItem:getPositionX()+iconW/2-10, needPropItem:getPositionY()+iconW/2-10), "newUI_replaceFlag.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
            else
                G_addSp(costNode, ccp(0, 0), "iconBg_blue.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
                G_addSp(costNode, ccp(0, 0), "ac_yxzhq_question.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
            end
        end

        local function refrshGetNode()
            if getNode and G_isNull(getNode) == false then
                getNode:removeFromParentAndCleanup(true)
                getNode = nil
            end
            getNode = CCNode:create()
            getNode:setAnchorPoint(ccp(0.5,0.5))
            getNode:setPosition(ccp(getNodeX, iconY))
            getNode:setContentSize(CCSizeMake(1, 1))
            backSprie:addChild(getNode)
            if getIdx then
                local getProp = poolGet[getIdx]
                local targetPropItem = G_addItem(getNode, self.layerNum, ccp(0, 0), iconW, getProp, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=1})
                G_addSp(getNode, ccp(targetPropItem:getPositionX()+iconW/2-10, targetPropItem:getPositionY()+iconW/2-10), "newUI_replaceFlag.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
            else
                G_addSp(getNode, ccp(0, 0), "iconBg_blue.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
                G_addSp(getNode, ccp(0, 0), "ac_yxzhq_question.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})
            end
        end

        refrshCostNode()
        refrshGetNode()

        local function selectProp(a, b, tag)
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            -- 选奖励弹板
            require "luascript/script/game/scene/gamedialog/activityAndNote/acXzzzRewardSelectSD"
            local titleStr = getlocal("ac_xyzhq_lb_chooseTitle"..tag)
            local rPool = tag == 1 and poolCost or poolGet

            local rTable = {}
            for k, v in pairs(rPool) do -- 所有的奖励
                table.insert(rTable, {itemInfo=v, index=k})
            end

            local curSelectIndex
            if tag == 1 then
                curSelectIndex = costIdx
            else
                curSelectIndex = getIdx
            end
            local td = acXzzzRewardSelectSD:new()
            local function confirmCallBack(rIdx)
                G_showTipsDialog(getlocal("ac_hhjj_lb4"))

                if tag == 1 then
                    costIdx = rIdx
                    self.selectTb[itemIndex][1] = rIdx
                    refrshCostNode()
                elseif tag == 2 then
                    getIdx = rIdx
                    self.selectTb[itemIndex][2] = rIdx
                    refrshGetNode()
                end

                if btnExchange then
                    if costIdx == nil or getIdx == nil or ln <= 0 then
                        btnExchange:setEnabled(false)
                    else
                        btnExchange:setEnabled(true)
                    end
                end
            end
            local descStr = tag == 1 and getlocal("ac_xyzhq_lb_chooseDesc1") or getlocal("ac_jyzdy_tips3")
            local params = {layerNum = self.layerNum+1, acType=(tag == 1) and "yxzhq" or nil, titleStr = titleStr, width = 540, height = 525, dataTb={okBtnStr = getlocal("heroMiniSter_lb13"),tipsText = descStr,confirmFun=confirmCallBack, rTb=rTable, curIdx=curSelectIndex}}
            td:init(params)
        end
        -- 消耗的
        local costTouch = G_addScale9Sp(backSprie, ccp(costNodeX, iconY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=4, tag=1, callFun=selectProp})
        -- 箭头
        local arrowSp = G_addSp(backSprie, ccp(190, iconY), "newUI_arrow2.png", {scale=0.8,noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
        -- 获得的
        local getTouch = G_addScale9Sp(backSprie, ccp(getNodeX, iconY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=4, tag=2, callFun=selectProp})

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acYxzhqTab2:showRewardPanel(retData)
    local rData = retData.rewards or {}
    FormatItem2(retData.rewards, true, false)
    -- 奖励
    local rewards = FormatItem(rData)

    local drawNum = #rewards

    if self.drawBkg then
        self.drawBkg:removeFromParentAndCleanup(true)
        self.drawBkg = nil
    end
    self.drawBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=30, layerNum=self.layerNum, touchNum=10, callFun=function()
            if self.drawBkg then
                self.drawBkg:removeFromParentAndCleanup(true)
                self.drawBkg = nil
            end
        end})
    local iw = 100
    local iconInterval = 20
    local tempRNum = math.min(5, #rewards)

    local rBg = G_addSp(self.drawBkg, ccp(G_SW*0.5, G_SH*0.5+168), "ac_jlby_bkg4.png", {anchorCcp=ccp(0.5, 0.5), childNum=0})
    local rTilteLb = G_addLb(rBg, ccp(G_getW(rBg)*0.5, G_getH(rBg)-92), getlocal("ac_xyzhq_lb_drawResult"), G_getLS(30,20), {anchorCcp=ccp(0.5, 0.5)})
    local beginX = drawNum == 1 and G_SW*0.5 or ((G_getW(rBg) - (iw+iconInterval)*tempRNum + iconInterval)/2 + iw/2)

    for i = 1, #rewards, 1 do
        local iconX = beginX + (i-1)%tempRNum * (iconInterval+iw)
        local iconY = i > 5 and G_getH(rBg)-285 or G_getH(rBg)-170
        if drawNum <= 1 then
            iconY = G_getH(rBg)-220
        end
        G_addItem(rBg, self.layerNum, ccp(iconX, iconY), iw, rewards[i], {anchorCcp=ccp(0.5,0.5),touchNum=2,isShowNum=true})
    end
end

function acYxzhqTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
        if self.redPoint_pri and G_isNull(self.redPoint_pri) == false then
            local flag, rFlag = acYxzhqVoApi:getPriUnlockFlag()
            self.redPoint_pri:setVisible(flag==1 and rFlag == 0)
        end

        -- 剩余兑换次数提示
        if self.leftNumLb and G_isNull(self.leftNumLb) == false then
            local ln, total = acYxzhqVoApi:getLeftCollectNum()
            local str = getlocal("ac_xyzhq_lb_leftNum2", {ln, total})
            self.leftNumLb:setString(str)
        end
    end
end

function acYxzhqTab2:tick()
    local vo=activityVoApi:getActivityVo("yxzhq")
	if vo and activityVoApi:isStart(vo) == true then

    end
end