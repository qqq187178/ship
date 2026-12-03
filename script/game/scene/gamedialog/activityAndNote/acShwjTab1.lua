acShwjTab1={}

function acShwjTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index=self
    nc.proItem = {}
    return nc
end 

function acShwjTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acShwjTab1:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acShwjTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acShwjTab1:initTableView()
    local acVo = acShwjVoApi:getAcVo()

    local cfg = acShwjVoApi:getAcCfg()
    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = acShwjVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})

    local topBkg = G_addSp(self.bgLayer, ccp(G_SW*0.5,G_SH - 200), "ac_shwj_banner.png", {anchorCcp=ccp(0.5,1)})
    G_addOneEff(topBkg, getCenterPoint(topBkg), 10, "ac_shwj_eff_banner", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})
    G_addWrapLb(topBkg ,ccp(25, G_getH(topBkg)*0.5),getlocal("ac_shwj_desc"),G_getLS(18,16),390,{anchorCcp=ccp(0,0.5),lbType = "left"})
    local function gotoFun()
        local layNum = self.layerNum+1
        G_closeAllCommonDialog()
        shipFormationVoApi:showMainDialog(layNum,"bswj")
    end
    G_addBtn(topBkg, self.layerNum, ccp(G_getW(topBkg)-30, G_getH(topBkg)*0.5), getlocal("activity_heartOfIron_goto"), "newUI_btn5.png", "newUI_btn5.png", gotoFun, {anchorCcp=ccp(1, 0.5),childNum = 1, touchNum=5})

    -- top name bkg
    local nameBkg = G_addSp(self.bgLayer, ccp(G_SW*0.5, G_getPy(topBkg)-G_getH(topBkg)-35), "ac_shwj_desc_bkg.png",{anchorCcp=ccp(0.5, 1)})
    G_addWrapLb(nameBkg, ccp(66,G_getH(nameBkg)*0.5), getlocal("ac_shwj_task_lb1",{acVo.bz1}), G_getLS(18,16), 160, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorBlue})
    G_addWrapLb(nameBkg, ccp(250,G_getH(nameBkg)*0.5), getlocal("ac_shwj_task_lb2"), G_getLS(18,16), 160, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    G_addWrapLb(nameBkg, ccp(560,G_getH(nameBkg)*0.5), getlocal("ac_shwj_task_lb3"), G_getLS(18,16), 160, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

    local acCfg = acShwjVoApi:getAcCfg()
    self.cfg1Len = 0
    for k,v in pairs(acCfg.taskList1) do
        self.cfg1Len = self.cfg1Len + 1
    end

    self.tvH = G_getPy(nameBkg)-G_getH(nameBkg) - 10
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, self.tvH),nil)
    self.tv:setPosition(ccp(0, 10))
    self.tv:setMaxDisToBottomOrTop(5)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(self.tv,1)

    local function buyFun()
        acShwjVoApi:showBuySD(self.layerNum+1,callback)
    end
    if acShwjVoApi:isDrawRankRewardTime()==false and acShwjVoApi:drawOver()==false then
        local buyBtn=G_addSp(self.bgLayer, ccp(G_SW-80, 80), "ac_shwj_box.png",{anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, callFun=buyFun, touchNum=6})
        G_addShake(buyBtn)
        G_addOneEff(buyBtn, ccp(G_getW(buyBtn)*0.5, G_getH(buyBtn)*0.5), 10, "ac_shwj_eff__big_box_glow", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})
    end

    -- -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0, 10+self.tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=3})
    
end

function acShwjTab1:eventHandler(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    local acCfg = acShwjVoApi:getAcCfg()
    local acVo = acShwjVoApi:getAcVo()
    local cellLen = self.cfg1Len
    local cellH = 95 * cellLen + 90
    local leftCenterX = 250
    local itemW=70
    local itemW2 = 70+10
    local posTb = {{leftCenterX}, {leftCenterX-itemW2*0.5, leftCenterX+itemW2*0.5}, {leftCenterX-itemW2, leftCenterX, leftCenterX+itemW2}}
    
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(G_SW, cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkAddTask(cellBkg, tid, cfg)
            local cfg1 = acCfg.taskList1
            local cfg2 = acCfg.taskList2
            for k,v in pairs(cfg2) do
                if tid==v.tl1  then
                    local function showReward()
                        G_showReward_new(self.layerNum+1, CCSizeMake(600, 600), nil, nil, {}, {v.r}, getlocal("ac_jjhd_award"))
                    end
                    local curTaskNum = 0
                    local isDrawed = false
                    if acVo.t2 and acVo.t2[k] then
                        curTaskNum = math.min(acVo.t2[k][1], v.v)
                        isDrawed = acVo.t2[k][2]==1
                    end

                    local proW = 560-leftCenterX
                    G_addScale9Sp(cellBkg, ccp(leftCenterX, G_getH(cellBkg)*0.5), "ac_shwj_pro_bkg.png", CCRect(8,8,1,1), CCSizeMake(proW, 20), {anchorCcp=ccp(0,0.5), childNum=1})

                    if curTaskNum<v.v then
                        -- 未完成
                        proW = (560-leftCenterX) * curTaskNum/v.v
                        G_addSp(cellBkg, ccp(560, G_getH(cellBkg)*0.5), "ac_shwj_box_gray.png",{anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, callFun=showReward, touchNum=2})
                    elseif isDrawed==true then
                        -- 已领取
                        local sp=G_addSp(cellBkg, ccp(560, G_getH(cellBkg)*0.5), "ac_shwj_box_drawed.png",{anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, callFun=showReward, touchNum=2})
                        acShwjTab1:showGou(sp)
                    else
                        -- 完成未领取
                        local function drawFun()
                            local function ttcallFun(fn,data)
                                local ret,sData=base:checkServerData(data)
                                if ret==true and sData.data then
                                    if sData.data.shwj then
                                        acShwjVoApi:updateData(sData.data.shwj)
                                    end
                                    if sData.data.reward then
                                        FormatItem2(sData.data.reward,true,true)
                                    end

                                    G_dadian2("ac_shwj_task2_"..k, 1)
                                    self:updateUI()
                                end
                            end
                            socketHelper:shwj_receive(2, k, ttcallFun)
                        end
                        local sp=G_addSp(cellBkg, ccp(560, G_getH(cellBkg)*0.5), "ac_shwj_box_canDraw.png",{anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, callFun=drawFun, touchNum=4})
                        
                        self:showLightEff(sp)
                    end
                    G_addScale9Sp(cellBkg, ccp(leftCenterX, G_getH(cellBkg)*0.5), "ac_shwj_pro.png", CCRect(8,8,1,1), CCSizeMake(proW, 14), {anchorCcp=ccp(0,0.5), childNum=1})
                    local taskNameStr = getlocal("ac_shwj_task_"..v.tt, {FormatNumber(curTaskNum) , FormatNumber(v.v)})
                    G_addWrapLb(cellBkg, ccp(leftCenterX+40, G_getH(cellBkg)*0.5-8), taskNameStr, 14, 560-leftCenterX-90, {anchorCcp=ccp(0, 1)})

                    local needCfg1 = cfg1[v.tl1]
                    -- if acVo.bz1 >= needCfg1.v then
                    --     G_addScale9Sp(cellBkg, ccp(leftCenterX, G_getH(cellBkg)*0.5), "ac_shwj_pro.png", CCRect(8,8,1,1), CCSizeMake(560-leftCenterX, 16), {anchorCcp=ccp(0,0.5), childNum=1})
                    -- else
                    --     G_addScale9Sp(cellBkg, ccp(leftCenterX, G_getH(cellBkg)*0.5), "ac_shwj_pro_bkg.png", CCRect(8,8,1,1), CCSizeMake(560-leftCenterX, 16), {anchorCcp=ccp(0,0.5), childNum=1})
                    -- end
                    if v.tl2 then
                        local sy = cellH-47-cfg1[cfg2[v.tl2].tl1].index*95 + 95
                        local ey = cellH-47-needCfg1.index*95 + 95
                        G_addScale9Sp(cell, ccp(568, sy), "ac_shwj_pro_bkg.png", CCRect(8,8,1,1), CCSizeMake(20, sy-ey), {anchorCcp=ccp(0.5,1), childNum=2})
                        if acVo.bz1 >= needCfg1.v and acShwjTab1:isTaskOver(v.tl2) then
                            G_addScale9Sp(cell, ccp(568, sy), "ac_shwj_pro.png", CCRect(8,8,1,1), CCSizeMake(14, sy-ey), {anchorCcp=ccp(0.5,1), childNum=2})
                        end
                    end
                    return   
                end
            end
        end

        local function addItem(cellBkg, tid, cfg)
            local itemTb = FormatItem2(cfg.r)
            local leftItemLen = #itemTb
            local posTb2 = posTb[leftItemLen]
            for k,v in pairs(itemTb) do
                local function rdFunc()
                    return true
                end
                local item,scale=G_addItem(cellBkg,self.layerNum,ccp(posTb2[k], G_getH(cellBkg)*0.5),70,v,{isShowNum = true,callFun = rdFunc,anchorCcp = ccp(0.5,0.5), childNum=10})
                if acVo.bz1 < cfg.v then
                    -- 未达到
                elseif acShwjVoApi:hasDrawed(tid) then
                    -- 领取过
                    acShwjTab1:showGou(item, 1/scale)
                else
                    local function drawFun()
                        local function ttcallFun(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true and sData.data then
                                if sData.data.shwj then
                                    acShwjVoApi:updateData(sData.data.shwj)
                                end
                                if sData.data.reward then
                                    FormatItem2(sData.data.reward,true,true)
                                end
                                G_dadian2("ac_shwj_task1_"..tid, 1)
                                self:updateUI()
                            end
                        end
                        socketHelper:shwj_receive(1, tid, ttcallFun)
                    end
                    -- 可领取
                    G_addScale9Sp(cellBkg,ccp(posTb2[k], G_getH(cellBkg)*0.5), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(70,70), {anchorCcp=ccp(0.5, 0.5), opacity=110, layerNum=self.layerNum, callFun=drawFun, touchNum=4})
                    self:showLightEff(item)
                end
            end
        end

        local function addBox(cellBkg, tid, cfg)
            local function showReward()
                G_showReward_new(self.layerNum+1, CCSizeMake(600, 600), nil, nil, {}, {cfg.r}, getlocal("ac_jjhd_award"))
            end
            if acVo.bz1 < cfg.v then
                -- 未达到
                G_addSp(cellBkg, ccp(leftCenterX, G_getH(cellBkg)*0.5), "ac_shwj_box_gray.png",{anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, callFun=showReward, touchNum=4})
            elseif acShwjVoApi:hasDrawed(tid) then
                -- 领取过
                local sp=G_addSp(cellBkg, ccp(leftCenterX, G_getH(cellBkg)*0.5), "ac_shwj_box_drawed.png",{anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, callFun=showReward, touchNum=4})
                acShwjTab1:showGou(sp)
            else
                -- 可领取
                local function drawFun()
                    local function ttcallFun(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data then
                            if sData.data.shwj then
                                acShwjVoApi:updateData(sData.data.shwj)
                            end
                            if sData.data.reward then
                                FormatItem2(sData.data.reward,true,true)
                            end
                            G_dadian2("ac_shwj_task1_"..tid, 1)
                            self:updateUI()
                        end
                    end
                    socketHelper:shwj_receive(1, tid, ttcallFun)
                end
                local sp = G_addSp(cellBkg, ccp(leftCenterX, G_getH(cellBkg)*0.5), "ac_shwj_box_canDraw.png",{anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, callFun=drawFun, touchNum=4})
                self:showLightEff(sp)
            end
            
        end
        

        G_addScale9Sp(cell, ccp(leftCenterX+8, cellH-47), "ac_shwj_pro_bkg.png", CCRect(8,8,1,1), CCSizeMake(20, cellH-95-90), {anchorCcp=ccp(0.5,1), childNum=2}) 
        local proH = 0 
        for k,v in pairs(acCfg.taskList1) do
            G_addSp(cell, ccp(G_SW*0.5, cellH-(v.index-1)*95), "ac_shwj_cellBkg.png",{anchorCcp=ccp(0.5, 1), childNum=1})
            local cellBkg = G_addSp(cell, ccp(G_SW*0.5, cellH-(v.index-1)*95), "ac_shwj_cellBkg.png",{anchorCcp=ccp(0.5, 1), opacity=0, childNum=3})
            local ch=G_getH(cellBkg)
            G_addWrapLb(cellBkg, ccp(65,ch*0.5), v.v, G_getLS(18,16), 60, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorBlue})

            if v.v < acVo.bz1 then
                proH = proH + 95
            end
            if v.rt==1 then
                addItem(cellBkg, k, v)
            else
                addBox(cellBkg, k, v)
            end
            checkAddTask(cellBkg, k, v)
        end
        local proH = math.min(proH, cellLen*95-95)
        G_addScale9Sp(cell, ccp(leftCenterX+8, cellH-47), "ac_shwj_pro.png", CCRect(8,8,1,1), CCSizeMake(14, proH), {anchorCcp=ccp(0.5,1), childNum=2})

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acShwjTab1:isTaskOver(tid)
    local vo = acShwjVoApi:getAcVo()
    local taskCfg = acShwjVoApi:getAcCfg("taskList2")
    for k,v in pairs(vo.t2 or {}) do
        if k == tid and v[1]>=taskCfg[k].v then
            return true
        end
    end
    return false
end

function acShwjTab1:showLightEff(sp)
    local parentSp = sp:getParent()
    G_addOneEff(parentSp, ccp(G_getPx(sp), G_getPy(sp)), 10, "ac_shwj_eff_box_glow", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})
end

function acShwjTab1:showGou(sp, scale)
    G_addSp(sp, ccp(G_getW(sp), 0), "ac_shwj_gou.png",{anchorCcp=ccp(1, 0), childNum=12, scale=scale})
end

function acShwjTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end