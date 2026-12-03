--合成工厂
hcgcVoApi={
    -- isInGuide = nil,
    require "luascript/script/config/gameconfig/mergeFactoryCfg",
    guidTb={p104=1, p204=1}
}

function hcgcVoApi:disPose()
    self.cellTb=nil
    self.guidTb={p104=1, p204=1}
end

function hcgcVoApi:setGuidId(pid)
    -- <10防止无限加超出number上限
    if self.guidTb[pid] and self.guidTb[pid]<10 then
        self.guidTb[pid]=self.guidTb[pid]+1
    end
end

-- 新手如果跳过了，某些物品前几次仍然产出特定物品
function hcgcVoApi:getGuidId(pid)
    local cfg={p104={"p501","p901","p501","p501"}, p204={"p1001"}}
    local num=self.guidTb[pid]

    for k,v in pairs(cfg) do
        if pid==k and v[num] then
            return {key=v[num]}
        end
    end
end

function hcgcVoApi:getData(callBack)
    self.hNum=8
    self.lNum=7
    self.cellW=84
    self.storenum=mergeFactoryCfg.initStorage --当前仓库容量
    self.task2={} --任务列表
    self.props={} --合成的道具
    self.props2={} --获得的道具
    self.task1=0 --目标任务第几个
    self.limitlist={} --每日获取物品记录，用来判断超上限的
    self.shop={} --商店数据
    self.buyEneryNum=0 --今日购买体力次数
    self.reftime=0 --0点时间戳
    -- self.hcTb={} --存储了所有合成的物品

    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.mergefactory~=nil then
                -- 初始化棋盘格基础数据
                self.cellTb={}
                local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=self:getDragCellData()
                for i=1,self.hNum do
                    for j=1,self.lNum do
                        local idx=(i-1)*self.lNum+j
                        self.cellTb[idx]={}
                        local cx=(j-1)*cw
                        local cy=(i-1)*cw
                        local sx=cx+bkgX
                        local sy=bkgY-bkgH+cy
                        self.cellTb[idx].cId=idx
                        self.cellTb[idx].l=j
                        self.cellTb[idx].h=i
                        self.cellTb[idx].cw=cw
                        self.cellTb[idx].cx=cx+cw*0.5
                        self.cellTb[idx].cy=cy+cw*0.5
                        self.cellTb[idx].sx=sx
                        self.cellTb[idx].sy=sy
                        self.cellTb[idx].rect=CCRect(sx, sy, cw, cw)
                    end
                end

                self:initCacheData(sData.data.mergefactory.info or {})

                self:refreshData(sData.data.mergefactory)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:mergefactory_update(nil, nil, onRequestEnd)
end

-- 用存储的数据初始化
function hcgcVoApi:initCacheData(data)
    local cellInfoTb={}
    print("init........", data.isFirst)
    G_dayin(data)
    if data.isFirst==nil then
        self.hideCellTb=mergeFactoryCfg.intiLockCell
        self.eneryNum=mergeFactoryCfg.energyStore --当前体力
        self.eneryTime=0 --能量时间戳

        for k,v in pairs(mergeFactoryCfg.init) do
            self.cellTb[v.cell].pid=v.pid
            self.cellTb[v.cell].state=v.state
            if v.pid and mergeFactoryCfg.mergeProp[v.pid].productPool then
                self:addBoxInfo(self.cellTb[v.cell])
            end
        end

    else
        -- self.hcTb=data.hcTb
        self.hideCellTb=data.hideCellTb or {}
        self.eneryTime=data.eneryTime
        self.guidTb=data.guidTb or self.guidTb
        if data.eneryNum<mergeFactoryCfg.energyStore then
            local getNum=math.floor((base.serverTime-data.eneryTime)/mergeFactoryCfg.energyCd)
            self.eneryNum=math.min(mergeFactoryCfg.energyStore, data.eneryNum+getNum)
        else
            self.eneryNum=data.eneryNum
        end

        -- {cid, pid, state}
        for k,v in pairs(data.cellTb) do
            self.cellTb[v[1]].pid=v[2]
            self.cellTb[v[1]].state=v[3]

            if v[2] and mergeFactoryCfg.mergeProp[v[2]] and mergeFactoryCfg.mergeProp[v[2]].productPool then
                self:addBoxInfo(self.cellTb[v[1]], v)
            end
        end

        self.props=data.props or {}
    end
end

function hcgcVoApi:getPoolByCfg(cfg)
    if self.task1>#mergeFactoryCfg.taskList1 then
        return cfg.productPool2
    else
        return cfg.productPool
    end
end

function hcgcVoApi:setUpdateCurSpFun(updateCurSp)
    self.updateCurSp=updateCurSp
end

-- -- 所有合成过的物品
-- function hcgcVoApi:getHcTb()
--     return self.hcTb
-- end

function hcgcVoApi:isOpen()
    return G_checkSwitchOpen("hcgc")
end

-- 合成工厂任务是否开启
function hcgcVoApi:taskIsOpen()
    if self:isOpen()==false then
        return false
    end

    if self.task1==-1 or self.task1==nil then
        return false
    end

    return true
end

function hcgcVoApi:getEneryTime()
    return self.eneryTime
end

function hcgcVoApi:setEneryTime(eneryTime)
    self.eneryTime=eneryTime
end

function hcgcVoApi:getBag()
    return self.props
end

function hcgcVoApi:setTask1(task1)
    self.task1=task1
end

-- 是否是当前任务需要的
function hcgcVoApi:isCurTaskNeed(pid)
    local tix=self:getCurTask1Idx()
    local cfg=mergeFactoryCfg.taskList1[tix]
    if tix==-1 or cfg==nil then
        return false
    end
    local needTb=FormatItem(cfg.need)
    for k,v in pairs(needTb) do
        if pid==v.key then
            return true
        end
    end
    return false
end

-- 查找棋盘上某个物品数量(非锁定状态)
function hcgcVoApi:findCellNum(pid)
    local num=0
    for k,v in pairs(self.cellTb) do
        if v.pid==pid and v.state==1 and self:cellIsHide(v.cid)==false then
            num=num+1
        end
    end
    return num
end

-- 删除任务需要的格子
function hcgcVoApi:delTaskCell(pid, num)
    for k,v in pairs(self.cellTb) do
        if v.pid==pid and v.state==1 then
            hcgcVoApi:clearCellInfo(v)
            num=num-1
            if num<1 then
                return
            end
        end
    end
end

-- 存储数据
function hcgcVoApi:sendCacheData(isSend, callBack)
    local tb={}
    tb.isFirst=1
    local cellTb={}
    for k,v in pairs(self.cellTb) do
        cellTb[k]=self:getCellCacheTb(k, v)
    end
    tb.cellTb=cellTb
    tb.eneryNum=self.eneryNum
    tb.eneryTime=self.eneryTime
    -- tb.hcTb=self.hcTb
    tb.props=self.props
    tb.guidTb=self.guidTb
    tb.hideCellTb=self.hideCellTb

    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data and sData.data.mergefactory then
            self:refreshData(sData.data.mergefactory)
            if callBack then
                callBack()
            end
        end
    end


    if isSend==true then
        socketHelper:mergefactory_update(tb, nil, onRequestEnd)
    else
        return tb, nil
    end
end

-- 获取货币数量
function hcgcVoApi:getSp2Num()
    return self.sp2
end

function hcgcVoApi:refreshData(data)
    if data.sp2 then
        self.sp2=data.sp2
    end
    if data.task2 then
        self.task2=data.task2  --任务列表
    end
    if data.props2 then
        self.props2=data.props2 --获得的道具
    end
    if data.task1 then
        self.task1=data.task1 --目标任务
    end
    if data.limitlist then
        self.limitlist=data.limitlist --每日获取物品记录，用来判断超上限的
    end
    if data.shop then
        self.shop=data.shop --商店数据
    end
    if data.storenum then
        self.storenum=data.storenum --当前仓库容量
    end
    if data.buyenergy then
        self.buyEneryNum=data.buyenergy --今日购买体力次数
    end
    if data.reftime then
        self.reftime=data.reftime --0点时间戳
    end
    if data.shop1 then
        self.shop1=data.shop1 
    end
    if data.shop2 then
        if self.shop2==nil or self.shop2.t~=data.shop2.t then
            print("abc.....22", self.showShopIcon)
            self.showShopIcon=true
        end
        self.shop2=data.shop2 
    end
    if data.shop3 then
        self.shop3=data.shop3 
    end
end

function hcgcVoApi:getShopIcon()
    local isShow = self.showShopIcon or false
    if isShow then
        return true
    elseif self.shop1 then
        for k,v in pairs(self.shop1.s) do
            if v==0 then
                local costCfg=mergeFactoryCfg.shopList[1][k].costGems or mergeFactoryCfg.shopList[1][k].costRes
                local costNum=costCfg[1]
                if costNum==0 then
                    return true
                end
            end
        end
    end
    return false
end

function hcgcVoApi:hideShopIcon()
    self.showShopIcon=false
end

function hcgcVoApi:getBuyEneryNum()
    return self.buyEneryNum
end

function hcgcVoApi:getShopTb()
    return self.shop1,self.shop2,self.shop3
end

function hcgcVoApi:getCurTask1Idx()
    return self.task1 or 0
end

-- 根据任务类型判断造船厂是否在进行中
function hcgcVoApi:isTaskIngByType_makeTank(bid)
    if self:taskIsOpen()==true and (bid==11 or bid==12) then
        local curIdx=self:getCurTask1Idx()
        for k,v in pairs(mergeFactoryCfg.taskList1) do
            if v.type==1 and v.building==bid and v.index>=curIdx then
                return v
            end
        end
    end
end

-- 根据任务类型判断造船是否在进行中
function hcgcVoApi:isTaskIngByType_tank(shipId)
    if self:taskIsOpen()==true then
        local curIdx=self:getCurTask1Idx()
        for k,v in pairs(mergeFactoryCfg.taskList1) do
            if v.type==3 and v.troop==shipId and v.index>=curIdx then
                return v
            end
        end
    end
end

-- 判断造船任务是否在进行中，根据建筑id判断是否是等级最高的建筑
function hcgcVoApi:isShowMakeTips(bid)
    local isMakeShip = false
    if self:taskIsOpen()==true then
        local curIdx=self:getCurTask1Idx()
        for k,v in pairs(mergeFactoryCfg.taskList1) do
            if v.type==3 and v.index==curIdx then
                isMakeShip=true
            end
        end
    end
    if isMakeShip==true then
        local bvo=buildingVoApi:getMaxLevelingVoByBtype(6)
        if bvo.id==bid then
            return true
        end
    end
end

-- 根据任务类型判断关卡是否在进行中
function hcgcVoApi:isTaskIngByType_chapter()
    if self:taskIsOpen()==true then
        local curIdx=self:getCurTask1Idx()
        for k,v in pairs(mergeFactoryCfg.taskList1) do
            if v.type==2 and v.index>=curIdx then
                return v
            end
        end
    end
end

function hcgcVoApi:setFullStep(fullStep)
    self.fullStep=fullStep
end

function hcgcVoApi:getFullStep()
    return self.fullStep
end

function hcgcVoApi:IsFull()
    if G_getCache("hcgc_task_guid7")=="true" then
        return false
    end

    if newGuidMgr and newGuidMgr:isNewGuiding()==true then
        return false
    end

    for k,v in pairs(self.cellTb) do
        if v.pid==nil then
            return false
        end
    end

    -- G_setCache("hcgc_isFull", "true")
    return true
end

-- 目标任务是否全部完成
function hcgcVoApi:task1_isOver()
    if self.task1==-1 then
        return true
    else
        return false
    end
end

function hcgcVoApi:getTask2()
    return self.task2
end

-- 所有任务是否完成
function hcgcVoApi:task2_isOver()
    if self:isStartTaskTab2()==false then
        return true
    end
    for k,v in pairs(self.task2) do
        if v[3]==0 then
            return false
        end
    end
    return true
end

function hcgcVoApi:getEneryNum()
    return self.eneryNum or 0
end

function hcgcVoApi:setEneryNum(eneryNum)
    self.eneryNum=math.max(0, eneryNum)
    if self.eneryTime==0 and self.eneryNum<mergeFactoryCfg.energyStore then
        self.eneryTime=base.serverTime
    elseif self.eneryNum>=mergeFactoryCfg.energyStore then
        self.eneryTime=0
    end
end

-- 获取限制道具已经获取的数量
function hcgcVoApi:getLimitItemNum(pid)
    return self.limitlist[pid] or 0
end

-- 替换某个格子数据
function hcgcVoApi:editCellInfo(cid, cInfo)
    self.cellTb[cid].pid=cInfo.pid
    self.cellTb[cid].state=cInfo.state
    self.cellTb[cid].boxInfo=cInfo.boxInfo
    -- self.cellTb[cid].dragSp:setTag(cid)
end

-- 交换格子内容
function hcgcVoApi:exchangeCellInfo(cId1, cId2)
    local cInfo1=G_clone(self.cellTb[cId1])
    local cInfo2=self.cellTb[cId2]

    self:editCellInfo(cId1, cInfo2)
    self:editCellInfo(cId2, cInfo1)
end

-- 清空格子数据
function hcgcVoApi:clearCellInfo(cell)
    print("clear....", cell.cId)
    cell.pid=nil
    cell.state=nil
    cell.clockSp=nil
    cell.dragSp=nil
    cell.boxInfo=nil
end

-- 清空格子
function hcgcVoApi:clearCell(cell)
    if cell.boxInfo and cell.boxInfo.clockSp then
        cell.boxInfo.clockSp:removeFromParentAndCleanup(true)
        cell.boxInfo.clockSp=nil
    end
    if cell.dragSp then
        cell.dragSp:stopAllActions()
        cell.dragSp:removeFromParentAndCleanup(true)
        cell.dragSp=nil
    end
    self:clearCellInfo(cell)
end


-- 初始化棋盘
function hcgcVoApi:initDragCell(parent)
    self.parent=parent

    for k,v in pairs(self.cellTb) do
        hcgcVoApi:addDragCell(v)
    end
end

-- 从背包添加物品到棋盘格
function hcgcVoApi:addCellByBag(infoTb)
    for k,v in pairs(self.cellTb) do
        if v.pid==nil then
            self.cellTb[k].pid=infoTb[2]
            self.cellTb[k].state=infoTb[3]
            infoTb[7]=base.serverTime
            self:addBoxInfo(self.cellTb[k], infoTb)
            self:addDragCell(self.cellTb[k])
            return true,self.cellTb[k]
        end
    end
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_main_tips_no_space"),30)
    return false
end

-- 添加物品到棋盘格
function hcgcVoApi:addCell(pid, state)
    for k,v in pairs(self.cellTb) do
        if v.pid==nil then
            self.cellTb[k].pid=pid
            self.cellTb[k].state=state or 1
            self:addBoxInfo(self.cellTb[k])
            self:addDragCell(self.cellTb[k])
            return true, self.cellTb[k]
        end
    end
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_main_tips_no_space"),30)
    return false,nil
end

-- 添加物品到棋盘格
function hcgcVoApi:addCellByPosId(pid, id, state)
    if self.cellTb[id].pid==nil then
        self.cellTb[id].pid=pid
        self.cellTb[id].state=state or 1
        self:addBoxInfo(self.cellTb[id])
        self:addDragCell(self.cellTb[id])
        return true, self.cellTb[id]
    end
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_main_tips_no_space"),30)
    return false,nil
end

function hcgcVoApi:clearCellSp()
    for k,v in pairs(self.cellTb) do
        if v.boxInfo and v.boxInfo.clockSp then
            v.boxInfo.clockSp:removeFromParentAndCleanup(true)
            v.boxInfo.clockSp=nil
        end
        if v.dragSp then
            v.dragSp:stopAllActions()
            v.dragSp:removeFromParentAndCleanup(true)
            v.dragSp=nil
        end
    end
end

function hcgcVoApi:addDragCell(cInfo, hideShowEff)
    local parent=self.parent
    if cInfo.pid then
        if cInfo.rect==nil then
            local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=self:getDragCellData()
            local sx=cInfo.cx+bkgX
            local sy=bkgY-bkgH+cInfo.cy
            cInfo.rect=CCRect(sx, sy, cw, cw)
        end
        if cInfo.boxInfo and cInfo.boxInfo.clockSp then
            cInfo.boxInfo.clockSp:removeFromParentAndCleanup(true)
            cInfo.boxInfo.clockSp=nil
        end
        if cInfo.dragSp then
            print("add...remove...", cInfo.cId, cInfo.dragSp)
            cInfo.dragSp:stopAllActions()
            cInfo.dragSp:removeFromParentAndCleanup(true)
            cInfo.dragSp=nil
        end
        local allChildNum=hcgcVoApi:getAllChildNum()
        local cw=hcgcVoApi:getDragCellW()
        local childNum=allChildNum-cInfo.cId
        local dragSp=G_addScale9Sp(parent, ccp(cInfo.cx, cInfo.cy), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(cw, cw), {anchorCcp=ccp(0.5,0.5), opacity=0, tag=cInfo.cId, childNum=childNum} )
        cInfo.dragSp=dragSp

        -- test --
        cInfo.dragSp:setScale(mergeFactoryCfg.mergeProp[cInfo.pid].picRate or 1)

        local pic="hcgc_icon_"..cInfo.pid..".png"
        if cInfo.state==3 then
            pic="hcgc_icon_def.png"
        end
        -- if cInfo.state==2 then
        --     local sp=GraySprite:createWithSpriteFrameName(pic)
        --     sp:setAnchorPoint(ccp(0.5,0.5))
        --     sp:setPosition(G_getW(dragSp)*0.5, G_getH(dragSp)*0.5)
        --     sp:setTag(1136)
        --     dragSp:addChild(sp)
        -- else
            G_addSp(dragSp, ccp(G_getW(dragSp)*0.5, G_getH(dragSp)*0.5), pic, {anchorCcp=ccp(0.5,0.5), tag=1136})
        -- end
        if self:isCurTaskNeed(cInfo.pid) and cInfo.state==1 then
            G_addSp(dragSp, ccp(cInfo.cw*0.5, cInfo.cw*0.5), "hcgc_ok.png", {anchorCcp=ccp(0.5,0.5)})
        end
        -- local lvBkg=G_addScale9Sp(dragSp, ccp(0,0), "ac_common_bkg.png", CCRect(1, 1, 1, 1), CCSizeMake(cw,cw), {anchorCcp=ccp(0,0), opacity=120} )
        -- local testLb=G_addWrapLb(dragSp, G_getC(dragSp), cInfo.pid, 18, 80, {anchorCcp=ccp(0.5,0.5), tag=999})

        if cInfo.state==2 then
            G_addSp(cInfo.dragSp, ccp(cInfo.cw*0.5, cInfo.cw*0.5), "hggc_cellMask.png", {anchorCcp=ccp(0.5,0.5), tag=888})
            
            -- G_addScale9Sp(dragSp, ccp(0,0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(cw, cw), {anchorCcp=ccp(0,0), opacity=180, tag=888} )
            -- testLb:setString(cInfo.pid.."不可动")
        elseif cInfo.state==1 then
            -- 可收获
            local cfg=mergeFactoryCfg.mergeProp[cInfo.pid]
            if cfg.getR then
                -- G_addSp(dragSp, ccp(0,0), "hcgc_canClk.png", {anchorCcp=ccp(0,0)} )
                -- testLb:setString(cInfo.pid.."可收获")
            elseif cfg.productPool then
                -- if cInfo.boxInfo.curCd then
                --     testLb:setString(cInfo.pid.."-"..cInfo.boxInfo.canGetNum.."-"..cInfo.boxInfo.getNum.."-"..cInfo.boxInfo.curCd.."-"..(cInfo.boxInfo.curAdd or "nil"))
                -- else
                --     testLb:setString(cInfo.pid.."-"..cInfo.boxInfo.canGetNum.."-"..cInfo.boxInfo.getNum)
                -- end
            end
        end

        if self:cellIsHide(cInfo.cId)==true then
            tolua.cast(self.parent:getChildByTag(100000+cInfo.cId),"CCSprite"):setVisible(false)
            dragSp:setVisible(false)
        end

        self:checkEff(cInfo)

        return dragSp
    end
end

-- 刷新棋盘特定格子内容
-- function hcgcVoApi:updateCell(cellTb)
--     self.updateCellTb={}
--     for k,v in pairs(cellTb) do
--         self.updateCellTb[k]=self.cellTb[v]
--     end

--     eventDispatcher:dispatchEvent("event.hcgc.updateCell")
-- end

function hcgcVoApi:addBoxInfo(cInfo, addInfo)
    -- 没数据说明时候第一次
    local boxInfo={}
    local cfg=mergeFactoryCfg.mergeProp[cInfo.pid]

    if cfg.productPool==nil then
        do return end
    end

    boxInfo.maxGetNum=cfg.productLimit --次级产物存量上限

    if addInfo==nil then
        boxInfo.canGetNum=cfg.initProductNums --初始获得时次级产物数量；
        boxInfo.getNum=1 --当前第几次获得
        if cfg.productCd then
            boxInfo.curCd=cfg.productCd[boxInfo.getNum] --产出次级产物cd
            boxInfo.curAdd=cfg.productAdd[boxInfo.getNum]
        end
    else
        -- {k, v.pid, v.state, v.canGetNum, v.getNum, v.curCd, v.time}
        local mTime=addInfo[7] and base.serverTime-addInfo[7] or nil --刚打开界面的时候，根据时间差计算获得物品cd
        local preCd=addInfo[6] --产出次级产物cd
        local getNum=addInfo[5] --当前第几次获得
        local canGetNum=addInfo[4] --获得时次级产物数量；

        while preCd and mTime and mTime>0 do
            -- 是否过了当前cd
            if mTime>preCd then
                mTime=mTime-preCd
                
                local addNum=cfg.productAdd[getNum]
                getNum=getNum+1
                if getNum>#cfg.productCd then
                    getNum=1
                end
                preCd=cfg.productCd[getNum] --产出次级产物cd

                canGetNum=canGetNum+addNum

                if canGetNum>=boxInfo.maxGetNum then
                    canGetNum=boxInfo.maxGetNum
                    mTime=0
                end
            else
                preCd=preCd-mTime
                mTime=mTime-preCd
            end
        end

        boxInfo.canGetNum=canGetNum --获得时次级产物数量；
        boxInfo.getNum=getNum --当前第几次获得
        if boxInfo.maxGetNum==nil or canGetNum>=boxInfo.maxGetNum then
            boxInfo.curCd=nil
            boxInfo.curAdd=0
        else
            boxInfo.curCd=preCd
            boxInfo.curAdd=cfg.productAdd[boxInfo.getNum]
        end
    end
    boxInfo.time=base.serverTime --时间戳，当玩家打开界面的时候每秒更新，刚打开界面的时候，根据时间差计算获得物品cd

    cInfo.boxInfo=boxInfo
end

function hcgcVoApi:getUpdateCellTb()
    return self.updateCellTb
end

-- 背包当前空间
function hcgcVoApi:getBagCellNum()
    return self.storenum
end

function hcgcVoApi:setBagCellNum(storenum)
    self.storenum=storenum
end

-- 获取背包
function hcgcVoApi:getBag()
    return self.props
end

-- 获取背包2
function hcgcVoApi:getBag2()
    return self.props2
end

function hcgcVoApi:getCellCacheTb(k, v)
    if v.boxInfo then
        if v.boxInfo.curCd then
            return {k, v.pid, v.state, v.boxInfo.canGetNum, v.boxInfo.getNum, v.boxInfo.curCd, v.boxInfo.time}
        else
            return {k, v.pid, v.state, v.boxInfo.canGetNum, v.boxInfo.getNum}
        end
    else
        return {k, v.pid, v.state}
    end
end

-- 背包添加物品 props={{id,num}, {}}
function hcgcVoApi:addBag(cInfo)
    local v=G_clone(cInfo)
    local infoTb=self:getCellCacheTb(1, v)
    table.insert(self.props, infoTb)
end

-- 背包删除物品 props={{id,num}, {}}
function hcgcVoApi:removeBag(pid, idx)
    table.remove(self.props, idx)
    -- for k,v in pairs(self.props) do
    --     if v[2]==pid then
    --         table.remove(self.props, k)
    --         return
    --     end
    -- end
end

function hcgcVoApi:getCInfoByPid(pid)
    for k,v in pairs(self.cellTb) do
        if v.pid==pid then
            return v
        end
    end
end

-- 放入背包
function hcgcVoApi:pushBag(cid)
    local cInfo=self.cellTb[cid]
    if #self.props>=self.storenum then
        local dragSp=cInfo.dragSp
        dragSp:setPosition(cInfo.cx, cInfo.cy)
        dragSp:getParent():reorderChild(dragSp,self:getAllChildNum()-cid)
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_store_max"),30)
        do return end
    end
    if cInfo.boxInfo and cInfo.boxInfo.clockSp then
        cInfo.boxInfo.clockSp:removeFromParentAndCleanup(true)
        cInfo.boxInfo.clockSp=nil
    end
    if cInfo.dragSp then
        cInfo.dragSp:stopAllActions()
        cInfo.dragSp:removeFromParentAndCleanup(true)
        cInfo.dragSp=nil
    end
    self:addBag(cInfo)
    self:clearCellInfo(cInfo)
    self.updateCurSp(cInfo, true)
end

-- 解锁格子
function hcgcVoApi:unLockCell(cell)
    cell.state=1
    self:zzwEff(cell)
end

-- 检查是否可以合成
function hcgcVoApi:canHC(pid)
    local needChapterNum=mergeFactoryCfg.mergeProp[pid].unlockFactor
    if needChapterNum then
        local curChapterNum=checkPointVoApi:getUnlockChapterNum()
        if curChapterNum<needChapterNum then
            hcgcVoApi:showCellLockPanel(3, pid)
            return false
        end
    end
    return true
end

-- 检查移动到当前位置触发的事件
function hcgcVoApi:canHC2(bkgRect, dragId, posTb, clkCidTb, callFun)
    local dragCell=self.cellTb[dragId]

    
    local spRect=dragCell.rect
    local cid, hNum, lNum=self:getCidByPos(posTb)
    local oldCell=self.cellTb[cid]

    local isMove=true
    
    if clkCidTb~=nil and cid~=clkCidTb[2] then
        isMove=false
    end
    -- 是否在棋盘格内
    if isMove==true and cid>0 and cid<=self.hNum*self.lNum and (oldCell.state==nil or oldCell.state~=3) and dragId~=cid then
        
        local oldPid=oldCell.pid
        if oldPid then
            local newPid=mergeFactoryCfg.mergeProp[oldCell.pid].upPid
            if oldPid==dragCell.pid and newPid then
                return true, oldCell
            end
        end
    end
    return false
end

-- 检查移动到当前位置触发的事件
function hcgcVoApi:checkMove(bkgRect, dragId, posTb, clkCidTb, callFun)
    local dragCell=self.cellTb[dragId]

    
    local spRect=dragCell.rect
    local cid, hNum, lNum=self:getCidByPos(posTb)
    local oldCell=self.cellTb[cid]

    local isMove=true
    
    if clkCidTb~=nil and cid~=clkCidTb[2] then
        isMove=false
    elseif self:isOpen()==false then
        isMove=false
    end
    -- 是否在棋盘格内
    if self:cellIsHide(cid)==false and isMove==true and cid>0 and cid<=self.hNum*self.lNum and (oldCell.state==nil or oldCell.state~=3) and dragId~=cid then
        
        local oldPid=oldCell.pid
        if oldPid then
            local newPid=mergeFactoryCfg.mergeProp[oldCell.pid].upPid
            if oldPid==dragCell.pid and newPid then
                print("合成")
                -- 如果不能合成，还原
                if self:canHC(newPid)==false then
                    local dragSp=dragCell.dragSp
                    dragSp:setPosition(dragCell.cx, dragCell.cy)
                    dragSp:getParent():reorderChild(dragSp,self:getAllChildNum()-dragId)
                    do return end
                end

                local function hcFun()
                    -- 显示合成后的
                    oldCell.pid=mergeFactoryCfg.mergeProp[oldCell.pid].upPid
                    -- self.hcTb[oldCell.pid]=1
                    self:addBoxInfo(oldCell)
                    -- oldCell.dragSp=self:addDragCell(oldCell)

                    self:unLockCell(oldCell)
                    self:clearCellInfo(dragCell)

                    local pType=mergeFactoryCfg.mergeProp[oldCell.pid].pType
                    if pType==5 then
                        PlayEffect(audioCfg.hcgc_ship1)
                    elseif pType==6 then
                        PlayEffect(audioCfg.hcgc_ship2)
                    elseif pType==7 then
                        PlayEffect(audioCfg.hcgc_ship3)
                    elseif pType==8 then
                        PlayEffect(audioCfg.hcgc_ship4)
                    else
                        PlayEffect(audioCfg.hcgc_hc)
                    end

                    -- 检查十字方向是和否有state=3的块，消除
                    local function checkFun(bInfo)
                        if bInfo and bInfo.dragSp and bInfo.state==3 and (bInfo.h==oldCell.h or bInfo.l==oldCell.l) then
                            bInfo.state=2
                            self:addDragCell(bInfo)
                            if self:cellIsHide(bInfo.cId)==false then
                                G_addOneEff(bInfo.dragSp, ccp(G_getW(bInfo.dragSp)*0.5, G_getH(bInfo.dragSp)*0.5), 12, "hcgc_eff_b", {anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
                            end
                            self:eff_select_huXi(bInfo)
                        end
                    end
                    checkFun(self.cellTb[oldCell.cId-1]) --left
                    checkFun(self.cellTb[oldCell.cId+1]) --right
                    checkFun(self.cellTb[oldCell.cId-self.lNum]) --bottom
                    checkFun(self.cellTb[oldCell.cId+self.lNum]) --top

                    self.updateCurSp(oldCell, true)

                    if clkCidTb~=nil and callFun then
                        callFun()
                    end

                    oldCell.dragSp:setScale(0)
                    E_scaleTo(oldCell.dragSp, 1.2, 0.3)
                    E_scaleTo(oldCell.dragSp, 1, 0.1, nil, 0.3)

                    -- G_setCache("hcgc_task_guid12", "")
                    if G_getCache("hcgc_task_guid12")=="false" then
                    elseif oldCell.pid and mergeFactoryCfg.mergeProp[oldCell.pid] and mergeFactoryCfg.mergeProp[oldCell.pid].getR then
                        require "luascript/script/config/gameconfig/hcgcGuidCfg"
                        G_setCache("hcgc_task_guid12", "true")
                        hcgcGuidCfg[12][1].flickerPos=ccp(oldCell.sx+oldCell.cw*0.5, oldCell.sy+oldCell.cw*0.5)
                        hcgcGuide:toNextStep(12, 1, "hcgc_task_guid12")
                    end
                end
                -- todo 合成特效
                -- 播放一个光效，生成一个新的，从小变大

                local function hcOkFun()
                    print("cid.....", cid, dragId)
                    if self.cellTb[cid].boxInfo and self.cellTb[cid].boxInfo.clockSp then
                        self.cellTb[cid].boxInfo.clockSp:removeFromParentAndCleanup(true)
                        self.cellTb[cid].boxInfo.clockSp=nil
                    end
                    self.cellTb[cid].dragSp:stopAllActions()
                    self.cellTb[cid].dragSp:removeFromParentAndCleanup(true)
                    self.cellTb[cid].dragSp=nil

                    if self.cellTb[dragId].boxInfo and self.cellTb[dragId].boxInfo.clockSp then
                        self.cellTb[dragId].boxInfo.clockSp:removeFromParentAndCleanup(true)
                        self.cellTb[dragId].boxInfo.clockSp=nil
                    end
                    self.cellTb[dragId].dragSp:stopAllActions()
                    self.cellTb[dragId].dragSp:removeFromParentAndCleanup(true)
                    self.cellTb[dragId].dragSp=nil

                    hcFun()
                end

                E_scaleTo(self.cellTb[cid].dragSp, 0, 0.1)
                E_scaleTo(self.cellTb[dragId].dragSp, 0, 0.1, hcOkFun)

            elseif oldCell.state==1 then
                print("交换")
                self:exchangeCellInfo(cid, dragId)
                
                print("pre...", dragId, self.cellTb[dragId].dragSp, self.cellTb[dragId].dragSp:getTag())
                print("pre...2", cid, self.cellTb[cid].dragSp, self.cellTb[cid].dragSp:getTag())
                -- todo 交换特效
                -- 当前位置的飞走
                local dragSp=dragCell.dragSp
                -- dragSp:setPosition(oldCell.cx, oldCell.cy)
                E_moveTo(dragSp, ccp(oldCell.cx, oldCell.cy), 0.2)
                dragSp:setTag(cid)
                dragSp:getParent():reorderChild(dragSp,self:getAllChildNum()-cid)

                local oldDragSp=oldCell.dragSp
                -- oldDragSp:setPosition(dragCell.cx, dragCell.cy)
                E_moveTo(oldDragSp, ccp(dragCell.cx, dragCell.cy), 0.2)
                oldDragSp:setTag(dragId)
                oldDragSp:getParent():reorderChild(oldDragSp,self:getAllChildNum()-dragId)

                self.cellTb[cid].dragSp=dragSp
                self.cellTb[dragId].dragSp=oldDragSp

                self.updateCurSp(oldCell, true)

                print("next...", dragId, self.cellTb[dragId].dragSp, self.cellTb[dragId].dragSp:getTag())
                print("next...2", cid, self.cellTb[cid].dragSp, self.cellTb[cid].dragSp:getTag())
            else
                print("还原拖拽目标")
                local dragSp=dragCell.dragSp
                -- dragSp:setPosition(dragCell.cx, dragCell.cy)
                E_moveTo(dragSp, ccp(dragCell.cx, dragCell.cy), 0.2)
                dragSp:getParent():reorderChild(dragSp,self:getAllChildNum()-dragId)
            end
        else
            print("移动到,其实也是交换")
            self:exchangeCellInfo(cid, dragId)
            -- self:updateCell({cid, dragId})

            for k,v in pairs(oldCell) do
                print(k,v)
            end
            print("aaaa...", dragId, cid)
            for k,v in pairs(dragCell) do
                print(k,v)
            end
            local dragSp=dragCell.dragSp
            dragSp:setPosition(oldCell.cx, oldCell.cy)
            dragSp:setTag(cid)
            dragSp:getParent():reorderChild(dragSp,self:getAllChildNum()-cid)
            oldCell.dragSp=dragCell.dragSp

            self:clearCellInfo(dragCell)
            self.updateCurSp(oldCell, true)
        end
    else
        print("不在棋盘内，还原", dragId, dragCell.cId, dragCell.pid)

        local dragSp=dragCell.dragSp
        dragSp:setPosition(dragCell.cx, dragCell.cy)
        dragSp:getParent():reorderChild(dragSp,self:getAllChildNum()-dragId)
    end
end

function hcgcVoApi:getTaskName(tCfg)
    local parmTb={}
    if tCfg.type==3 then
        parmTb={getlocal(tankCfg[tonumber(RemoveFirstChar(tCfg.troop))].name)}
    end
    return getlocal("hcgc_task1_name"..tCfg.type, parmTb)
end

-- 根据坐标计算在棋盘哪个格子内
function hcgcVoApi:getCidByPos(posTb)
    local bkgX,bkgY,bkgW,bkgH,cellW,hNum,lNum=self:getDragCellData()
    local cw=self.cellW
    local sx=posTb.x
    local sy=posTb.y
    local hNum=math.ceil((posTb.y-(bkgY-bkgH))/cw)-1
    local lNum=math.ceil((posTb.x-bkgX)/cw)
    local cid=hNum*self.lNum+lNum


    print("sdljflsjfsdlfjsfj", posTb.x, posTb.y, bkgX, bkgY-bkgH, hNum, lNum, cid)
    return cid, hNum, lNum
end

-- 根据点击坐标查找可拖动范围内的物体
function hcgcVoApi:getDragInfo(x,y)
    local bkgX,bkgY,bkgW,bkgH,cellW,hNum,lNum=self:getDragCellData()
    local cw=self.cellW
    for k,v in pairs(self.cellTb) do
        local vp=v.rect.origin
        local vs=v.rect.size
        if x>=vp.x and y>=vp.y and x<=vp.x+vs.width and y<=vp.y+vs.height then
            return k,v
        end
    end
end

function hcgcVoApi:showDialog()
    local function callFun()
        require "luascript/script/game/scene/gamedialog/hcgc/hcgcDialog"
        local td=hcgcDialog:new()
        local tbArr={}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("airship_build_name"),true,3)
        sceneGame:addChild(dialog,3)
    end
    self:getData(callFun)
end

function hcgcVoApi:getCellList()
    return self.cellTb
end

-- 可拖拽的容器信息
function hcgcVoApi:getDragCellData()
    local cellW=self:getDragCellW()
    local hNum=self.hNum
    local lNum=self.lNum
    local bkgW=lNum*cellW
    local bkgH=hNum*cellW
    local bkgX=(G_SW-bkgW)*0.5
    local bkgY=G_SH-G_is5x(230, 170)
    return bkgX,bkgY,bkgW,bkgH,cellW,hNum,lNum
end

-- 根据正常索引非实际id获取行列
function hcgcVoApi:getHLById(id)
    local hNum=math.ceil(id/self.lNum)
    local lNum=id%self.lNum
    if lNum==0 then
        lNum=self.lNum
    end
    return lNum,hNum
end

-- 棋盘格所有东西的层级上限
function hcgcVoApi:getAllChildNum()
    return 1000
end

-- 可拖拽的单元格宽度
function hcgcVoApi:getDragCellW()
    return self.cellW
end

function hcgcVoApi:getCellTbByType(pType)
    local allTb=mergeFactoryCfg.mergeProp
    local tb={}
    for k,v in pairs(allTb) do
        if v.pType==pType then
            table.insert(tb, v)
        end
    end

    local function sortFun(a,b)
        if a.lv<b.lv then
            return true
        end
    end
    table.sort(tb, sortFun)
    return tb
end

-- i信息面板
function hcgcVoApi:showInfoPanel(layerNum)
  require "luascript/script/game/scene/gamedialog/hcgc/hcgcInfoPanel"
  local sd=hcgcInfoPanel:new()
  sd:init(layerNum+1)
end

-- 物品详情界面
function hcgcVoApi:showCellInfoPanel(layerNum, pid)
  require "luascript/script/game/scene/gamedialog/hcgc/hcgcCellInfoPanel"
  local sd=hcgcCellInfoPanel:new()
  sd:init(layerNum+1, pid)
end

-- 背包界面
function hcgcVoApi:showBagPanel(layerNum)
  require "luascript/script/game/scene/gamedialog/hcgc/hcgcBagPanel"
  local sd=hcgcBagPanel:new()
  sd:init(layerNum+1)
end

-- 商店界面
function hcgcVoApi:showShopPanel(layerNum)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:refreshData(sData.data.mergefactory)
            require "luascript/script/game/scene/gamedialog/hcgc/hcgcShopPanel"
            local sd=hcgcShopPanel:new()
            sd:init(layerNum+1)
        end
    end
    local tb, taskInfo=self:sendCacheData()
    socketHelper:mergefactory_shop(tb, taskInfo, onRequestEnd)
end

-- 任务界面
function hcgcVoApi:showTaskPanel(layerNum, callBack, unlockEffFun)
  require "luascript/script/game/scene/gamedialog/hcgc/hcgcTaskPanel"
  local sd=hcgcTaskPanel:new()
  sd:init(layerNum+1, callBack, unlockEffFun)
end

-- 购买能量界面
function hcgcVoApi:showBuyEneryPanel(layerNum, callBack)
  require "luascript/script/game/scene/gamedialog/hcgc/hcgcBuyEneryPanel"
  local sd=hcgcBuyEneryPanel:new()
  sd:init(layerNum+1, callBack)
end

-- 购买货币界面
function hcgcVoApi:showBuySp2Panel(layerNum, callBack)
  require "luascript/script/game/scene/gamedialog/hcgc/hcgcBuySp2Panel"
  local sd=hcgcBuySp2Panel:new()
  sd:init(layerNum+1, callBack)
end

-- 合成失败解锁界面
function hcgcVoApi:showCellLockPanel(layerNum, pid)
  require "luascript/script/game/scene/gamedialog/hcgc/hcgcCellLockPanel"
  local sd=hcgcCellLockPanel:new()
  sd:init(layerNum+1, pid)
end

-- 清扫残骸界面
function hcgcVoApi:showCleanPanel(layerNum, tCfg, cleanFun)
    local function callFun()
        require "luascript/script/game/scene/gamedialog/hcgc/hcgcCleanPanel"
        local sd=hcgcCleanPanel:new()
        sd:init(layerNum+1, tCfg, cleanFun)

        if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkIfToNextWhenOpenCleanDialog then
            newGuidMgr:checkIfToNextWhenOpenCleanDialog()
        end
    end
    if self.cellTb==nil then
        self:getData(callFun)
    else
        callFun()
    end
end


function hcgcVoApi:reqData(cleanFun)
    local function callFun()
        if cleanFun then
            cleanFun()
        end
    end
    if self.cellTb==nil then
        self:getData(callFun)
    else
        callFun()
    end
end

function hcgcVoApi:showEff_huXi(cInfo)
    local sp=tolua.cast(cInfo.dragSp:getChildByTag(1136),"CCSprite")
    sp:stopAllActions()
    sp:setScale(1)
    local scaleTo1=CCScaleTo:create(1, 1.1)
    local scaleTo2=CCScaleTo:create(1, 1)
    -- local delayTime = CCDelayTime:create(0.17*4-0.2+2)
    local acArr=CCArray:create()
    acArr:addObject(scaleTo1)
    acArr:addObject(scaleTo2)
    -- acArr:addObject(delayTime)
    local seq=CCSequence:create(acArr)
    sp:runAction(CCRepeatForever:create(seq))
end

-- 呼吸特效
function hcgcVoApi:checkEff(cInfo)
    if cInfo==nil or cInfo.state~=1 then
        do return end
    end

    local function effFun1()
        -- self:showEff_huXi(cInfo)

        local sp=tolua.cast(cInfo.dragSp:getChildByTag(1136),"CCSprite")
        sp:stopAllActions()
        sp:setScale(1)
        local delayTime1 = CCDelayTime:create(0.5)
        local scaleTo1=CCScaleTo:create(0.5, 1.1)
        local scaleTo2=CCScaleTo:create(0.5, 1)
        local scaleTo3=CCScaleTo:create(0.5, 1.1)
        local scaleTo4=CCScaleTo:create(0.5, 1)
        local scaleTo5=CCScaleTo:create(0.5, 1.1)
        local scaleTo6=CCScaleTo:create(0.5, 1)
        local delayTime2 = CCDelayTime:create(1.5)
        local acArr=CCArray:create()
        acArr:addObject(delayTime1)
        acArr:addObject(scaleTo1)
        acArr:addObject(scaleTo2)
        acArr:addObject(scaleTo3)
        acArr:addObject(scaleTo4)
        acArr:addObject(scaleTo5)
        acArr:addObject(scaleTo6)
        acArr:addObject(delayTime2)
        local seq=CCSequence:create(acArr)
        sp:runAction(CCRepeatForever:create(seq))
    end

    local function rEffFun(sp, sp2)
        -- 外圈不停旋转
        E_rotateBy(sp, 360, 1, {isForever=true})

        local function effSp1Fun()
            -- 大小80%，透明度0% 
            sp:setOpacity(0)
            sp:setScale(0.8)
            local time=0.5
            ---（0.5s）---大小120% 透明度100% 
            E_scaleTo(sp, 1, 0.5, nil, time)
            E_fadeIn(sp, 0.5, nil, time)
            ---（0.5s）---大小80%透明度100%
            time=time+0.5
            E_scaleTo(sp, 0.8, 0.5, nil, time)
            ---（0.5s）---大小120% 透明度100%  
            time=time+0.5 
            E_scaleTo(sp, 1, 0.5, nil, time)
            ---（0.5s）---大小80%透明度100%
            time=time+0.5
            E_scaleTo(sp, 0.8, 0.5, nil, time)
            ---（0.5s）---大小120%  透明度100%
            time=time+0.5
            E_scaleTo(sp, 1, 0.5, nil, time)
            ---（0.5s）大小60%透明度0%----1.5s）
            time=time+0.5
            E_scaleTo(sp, 0.6, 0.5, nil, time)
            E_fadeOut(sp, 0.5, nil, time)

            -- 1.5s ---下一个循环
            time=time+0.5+1.5
            E_dealyFun(sp, time, effSp1Fun)
        end
        effSp1Fun()

        if sp2 then
            local function effSp2Fun()
                -- 大小90%透明度0%
                sp2:setOpacity(0)
                sp2:setScale(0.9)
                local time=0.5
                ---（0.5s）---大小100%透明度100%
                E_scaleTo(sp2, 1, 0.5, nil, time)
                E_fadeIn(sp2, 0.5, nil, time)
                -- 持续2s---
                time=time+3
                --（0.5s）---大小80% 透明度0%
                E_scaleTo(sp2, 0.8, 0.5, nil, time)
                E_fadeOut(sp2, 0.5, nil, time)
                ---（1.5s）---下一个循环
                time=time+1.5
                E_dealyFun(sp2, time, effSp2Fun)
            end
            effSp2Fun()
        end
    end
    
    local cfg=mergeFactoryCfg.mergeProp[cInfo.pid]
    if cInfo.boxInfo and cInfo.boxInfo.canGetNum then
        --可产出
        if cInfo.boxInfo.canGetNum>0 and cInfo.dragSp:getChildByTag(2000)==nil then
            effFun1()
            if cfg.specialShow==1 then
                -- G_addOneEff(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), 20, "hcgc_eff_aq", {delay = 0.08, tag=2000, isblend=false, opacity=180})
                -- G_addOneEff(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), 10, "hcgc_eff_al", {delay = 0.08, tag=2001, isblend=false, opacity=180})
                local qSp=G_addSp(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), "hcgc_eff_aq1.png", {anchorCcp=ccp(0.5,0.5), opacity=180, tag=2000})
                local sp2=G_addSp(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), "hcgc_eff_al1.png", {anchorCcp=ccp(0.5,0.5), opacity=180, tag=2001})
                rEffFun(qSp, sp2)
                
            elseif cfg.specialShow==2 then
                -- G_addOneEff(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), 20, "hcgc_eff_lq", {delay = 0.08, tag=2000, isblend=false, opacity=180})
                -- G_addOneEff(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), 10, "hcgc_eff_ll", {delay = 0.08, tag=2001, isblend=false, opacity=180})
                local qSp=G_addSp(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), "hcgc_eff_lq1.png", {anchorCcp=ccp(0.5,0.5), opacity=180, tag=2000})
                local sp2=G_addSp(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), "hcgc_eff_ll1.png", {anchorCcp=ccp(0.5,0.5), opacity=180, tag=2001})
                rEffFun(qSp, sp2)
            elseif cfg.specialShow==3 then
                -- G_addOneEff(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), 20, "hcgc_eff_aq", {delay = 0.08, tag=2000, isblend=false, opacity=180})
                local qSp=G_addSp(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), "hcgc_eff_aq1.png", {anchorCcp=ccp(0.5,0.5), opacity=180, tag=2000})
                rEffFun(qSp)
            elseif cfg.specialShow==4 then
                -- G_addOneEff(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), 20, "hcgc_eff_lq", {delay = 0.08, tag=2000, isblend=false, opacity=180})
                local qSp=G_addSp(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), "hcgc_eff_lq1.png", {anchorCcp=ccp(0.5,0.5), opacity=180, tag=2000})
                rEffFun(qSp)
            end
        elseif cInfo.boxInfo.canGetNum<1 and cInfo.dragSp:getChildByTag(2000)~=nil then
            local sp=tolua.cast(cInfo.dragSp:getChildByTag(2000),"CCSprite")
            sp:stopAllActions()
            sp:removeFromParentAndCleanup(true)
            sp=nil
            local sp=tolua.cast(cInfo.dragSp:getChildByTag(2001),"CCSprite")
            if sp then
                sp:stopAllActions()
                sp:removeFromParentAndCleanup(true)
                sp=nil
            end
            local sp=tolua.cast(cInfo.dragSp:getChildByTag(1136),"CCSprite")
            sp:stopAllActions()
            sp:setScale(1)
        end
    elseif cfg.getR and cInfo.dragSp:getChildByTag(2000)==nil then
        local playTb={1,2,3,4,5,6,7}
        for i=1,30 do
            table.insert(playTb, 8)
        end
        G_addOneEff(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), 37, "hcgc_eff_d", {playTb=playTb, anchorCcp=ccp(0.5,0.5), tag=2000, scale=0.8, blendInfo={GL_SRC_ALPHA, GL_ONE}})     
   end
end

-- 呼吸特效，图标和选中框
function hcgcVoApi:eff_select_huXi(cInfo, selectSp)
    if cInfo.state==3 then
        do return end
    end

    local sp=tolua.cast(cInfo.dragSp:getChildByTag(1136),"CCSprite")
    sp:stopAllActions()
    sp:setScale(1)

    local function checkEff()
        if cInfo.dragSp:getChildByTag(2000)~=nil then
            self:showEff_huXi(cInfo)
        end
    end

    local scaleTo1=CCScaleTo:create(0.17, 1.2)
    local scaleTo2=CCScaleTo:create(0.17, 0.95)
    local scaleTo3=CCScaleTo:create(0.17, 1.1)
    local scaleTo4=CCScaleTo:create(0.17, 1)
    local callFunc=CCCallFuncN:create(checkEff)
    local acArr=CCArray:create()
    acArr:addObject(scaleTo1)
    acArr:addObject(scaleTo2)
    acArr:addObject(scaleTo3)
    acArr:addObject(scaleTo4)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)

    if selectSp then
        -- selectSp:stopAllActions()
        selectSp:setScale(1)
        local scaleTo1=CCScaleTo:create(0.1, 1.05)
        local scaleTo2=CCScaleTo:create(0.1, 1)
        local acArr=CCArray:create()
        acArr:addObject(scaleTo1)
        acArr:addObject(scaleTo2)
        local seq=CCSequence:create(acArr)
        selectSp:runAction(seq)
    end
end

-- 寻找两个可以合成的物品，播放特效
function hcgcVoApi:findCanHcEff()
    if self.cellTb==nil then
        return
    end

    for k,v in pairs(self.cellTb) do
        for m,n in pairs(self.cellTb) do
            if self:cellIsHide(v.pid)==false and self:cellIsHide(n.pid)==false then
                if v.pid and n.pid and not(v.h==n.h and v.l==n.l) and v.pid==n.pid and v.state~=3 and n.state~=3 and (v.state==1 or n.state==1) and mergeFactoryCfg.mergeProp[v.pid] and mergeFactoryCfg.mergeProp[v.pid].upPid~=nil then
                    self:eff_select_huXi(v)
                    self:eff_select_huXi(n)
                    return
                end
            end
        end
    end
end

-- 输出特效
function hcgcVoApi:outPutEff(startCell, targetCell)
    local tSp=tolua.cast(targetCell.dragSp:getChildByTag(1136),"CCSprite")
    targetCell.dragSp:setPosition(startCell.cx, startCell.cy)
    -- targetCell.dragSp:setVisible(false)

    local function showEffFun()
        G_addOneEff(targetCell.dragSp, ccp(G_getW(targetCell.dragSp)*0.5, G_getH(targetCell.dragSp)*0.5), 6, "hcgc_eff_a", {delay = 0.08, anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
    end
    local disNum=G_getDistance(startCell.cx, startCell.cy, targetCell.cx, targetCell.cy)/3
    local acArr = CCArray:create()
    local bezier=ccBezierConfig()
    local addX=startCell.cx>targetCell.cx and -disNum or disNum
    local addY=startCell.cy>=targetCell.cy and -disNum or disNum
    bezier.controlPoint_1=ccp(startCell.cx+addX,startCell.cy+addY)
    bezier.controlPoint_2=ccp(startCell.cx+addX,startCell.cy+addY)
    bezier.endPosition=ccp(targetCell.cx, targetCell.cy)

    local bezierForward=CCBezierTo:create(0.2, bezier)
    local callFunc=CCCallFunc:create(showEffFun)
    acArr:addObject(bezierForward)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    targetCell.dragSp:runAction(seq)

    E_fadeIn(tSp, 0.1)
end

function hcgcVoApi:outPutEff_bag(cInfo, bagRect)
    local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=hcgcVoApi:getDragCellData()
    local sx=bkgX+bagRect.x+150
    local sy=bagRect.y+bagRect.h*0.5-(bkgY-bkgH)
    cInfo.dragSp:setPosition(sx, sy)

    local tSp=tolua.cast(cInfo.dragSp:getChildByTag(1136),"CCSprite")
    local allChildNum=hcgcVoApi:getAllChildNum()
    local childNum=allChildNum-cInfo.cId
    cInfo.dragSp:getParent():reorderChild(cInfo.dragSp, allChildNum+100)

    local function showEffFun()
        cInfo.dragSp:getParent():reorderChild(cInfo.dragSp, childNum)
        G_addOneEff(cInfo.dragSp, ccp(G_getW(cInfo.dragSp)*0.5, G_getH(cInfo.dragSp)*0.5), 6, "hcgc_eff_a", {delay = 0.08, anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
    end
    local disNum=G_getDistance(cInfo.cx, cInfo.cy, sx, sy)/10
    local acArr = CCArray:create()
    local bezier=ccBezierConfig()
    local addX=sx>cInfo.cx and -disNum or disNum
    local addY=sy>=cInfo.cy and -disNum or disNum
    bezier.controlPoint_1=ccp(sx+addX,sy+addY)
    bezier.controlPoint_2=ccp(sx+addX,sy+addY)
    bezier.endPosition=ccp(cInfo.cx, cInfo.cy)

    local bezierForward=CCBezierTo:create(0.2, bezier)
    local callFunc=CCCallFunc:create(showEffFun)
    acArr:addObject(bezierForward)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    cInfo.dragSp:runAction(seq)

    E_fadeIn(tSp, 0.1)
end

-- 蜘蛛网特效
function hcgcVoApi:zzwEff(cInfo)
    if cInfo.dragSp==nil then
        self:addDragCell(cInfo)
        do return end
    end

    local zzwSp=tolua.cast(cInfo.dragSp:getChildByTag(888),"CCSprite")
    if zzwSp==nil then
        self:addDragCell(cInfo)
        do return end
    end
    local function removeFun()
        self:addDragCell(cInfo, true)
    end

    local scaleTo = CCScaleTo:create(0.2, 0.85)
    local scaleTo2 = CCScaleTo:create(0.2, 1.2)
    local callFunc=CCCallFuncN:create(removeFun)

    local acArr = CCArray:create()
    acArr:addObject(scaleTo)
    acArr:addObject(scaleTo2)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    zzwSp:runAction(seq)

    E_fadeOut(zzwSp, 0.2, nil, 0.4)
end

-- 飞出去特效
function hcgcVoApi:flyEff(cInfo, callBack)
    local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=self:getDragCellData()
    local flyItem=FormatItem(mergeFactoryCfg.mergeProp[cInfo.pid].getR)[1]
    local stPos=ccp(cInfo.cx, cInfo.cy)
    local etPos=ccp(bkgW*0.5, -200-(bkgY-bkgH))
    local topY=bkgY+200
    print("sdlfjldsfj", flyItem.key)
    if flyItem.key=="gems" then
        flyItem.pic="IconGold.png"
        etPos=ccp(5, bkgY-30)
    elseif flyItem.key=="sp2" then
        etPos=ccp(130, bkgY-30)
    elseif flyItem.key=="sp1" then
        etPos=ccp(295, bkgY-30)
    else
        flyItem.pic="hcgc_icon_"..cInfo.pid..".png"
    end

    G_addOneEff(self.parent, stPos, 7, "hcgc_eff_d", {anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})

    local function flyFun(sp, dealyNum)
        local function removeFun()
            if sp then
                sp:stopAllActions()
                sp:removeFromParentAndCleanup(true)
                sp=nil
            end
        end
        E_moveTo(sp, etPos, 0.68, nil, dealyNum)
        E_rotateTo(sp, -360, 0.68, {dealy=dealyNum})
        E_scaleTo(sp, 0.6, 0.68, removeFun, dealyNum)
    end
    local allChildNum=hcgcVoApi:getAllChildNum()+10
    local sp1=G_addSp(self.parent, stPos, flyItem.pic, {anchorCcp=ccp(0.5,0.5), childNum=allChildNum})
    local sp2=G_addSp(self.parent, stPos, flyItem.pic, {anchorCcp=ccp(0.5,0.5), childNum=allChildNum})
    local sp3=G_addSp(self.parent, stPos, flyItem.pic, {anchorCcp=ccp(0.5,0.5), childNum=allChildNum})
    flyFun(sp1)
    flyFun(sp2, 0.1)
    flyFun(sp3, 0.1)
    local function endEff()
        if callBack then
            callBack()
        end
        if etPos.y>0 then
            G_addOneEff(self.parent, etPos, 7, "hcgc_eff_d", {anchorCcp=ccp(0.5,0.5), isOne=true, scale=0.5})
        end
    end
    E_dealyFun(self.parent, 0.68, endEff)
end

function hcgcVoApi:taskHasDraw()
    local tix=hcgcVoApi:getCurTask1Idx()
    local cfg=mergeFactoryCfg.taskList1[tix]
    if tix==-1 or cfg==nil then 
        return false, false
    end
    local needTb=FormatItem(cfg.need)
    local state1=true
    local state2=false

    for k,v in pairs(needTb) do
        local curNum=hcgcVoApi:findCellNum(v.key)
        if curNum<v.num then
            state1=false
        end
    end

    local infoTb=hcgcVoApi:getTask2()
    local taskTb=mergeFactoryCfg.taskList2

    for k,v in pairs(infoTb) do
        local cfg=taskTb[k][v[1]]
        local curNum = v[2]
        local maxNum = cfg.num[1]
        if curNum>=maxNum and v[3] == 0 then
            state2=true
        end
    end

    if self:isStartTaskTab2()==false then
        state2=false
    end

    return state1,state2
end

-- 是否开启第二个任务页签
function hcgcVoApi:isStartTaskTab2()
    if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.canShowTaskTab2 then
            return newGuidMgr:canShowTaskTab2()
    end
    return true
end


function hcgcVoApi:checkTaskGuid_n1()
    print("checkTaskGuid_n1")
    local idxTb={8}
    local hcgcGuidCfgIdxTb={8} --修改注意对应的字符串 hcgc_task_guid8
    self:checkTaskGuid(idxTb, hcgcGuidCfgIdxTb)
end

function hcgcVoApi:checkTaskGuid_n2()
    local idxTb={10, 12, 15}
    local hcgcGuidCfgIdxTb={9,10,11} --修改注意对应的字符串 hcgc_task_guid8
    self:checkTaskGuid(idxTb, hcgcGuidCfgIdxTb)
end

-- 目标N任务领取后，会到各个界面的时候触发指引
function hcgcVoApi:checkTaskGuid(idxTb, hcgcGuidCfgIdxTb)
    local curIdx=hcgcVoApi:getCurTask1Idx()

-- -- test
-- curIdx=16
-- idxTb={15}
-- hcgcGuidCfgIdxTb={11}
-- -- test

    for k,v in pairs(idxTb) do
        local tIdx=v+1
        local cIdx=hcgcGuidCfgIdxTb[k]
        local isFirst=G_getCache("hcgc_task_guid"..cIdx)

        -- print("fjdsfljfdlfs", k, tIdx, cIdx, isFirst, curIdx, isFirst=="" , curIdx==tIdx)

        if isFirst=="" and curIdx==tIdx then
            if tIdx==10+1 and buildingSlotVoApi:getFreeSlotNum()>2 then
                G_setCache("hcgc_task_guid9","true")
                hcgcGuide:toNextStep(9, 8, "hcgc_task_guid9")
                do return end
            elseif tIdx==10+1 and bagVoApi:getItemNumId(6267)<1 then
                G_setCache("hcgc_task_guid9","true")
                hcgcGuide:toNextStep(9, 5, "hcgc_task_guid9")
                do return end
            end
            G_setCache("hcgc_task_guid"..cIdx,"true")
            hcgcGuide:toNextStep(cIdx, 1, "hcgc_task_guid"..cIdx)
            do return end
        end
    end
end

function hcgcVoApi:cellIsHide(cid)
    for k,v in pairs(self.hideCellTb) do
        if cid==v then 
            return true
        end
    end
    return false
end

function hcgcVoApi:checkDelCell()
    local curIdx=self.task2["jq20"][1]
    local cfg=mergeFactoryCfg.taskList2["jq20"]
    -- print("lsdjflsdjflsdjf", curIdx)
    for k,v in pairs(cfg) do
        -- print(k, v.unlockCells)
        if k<curIdx and v.unlockCells then
            for m,n in pairs(v.unlockCells) do
                -- print("fdsfljfdlsf", m,n)
                self:delHideCell(n)
            end
        end
    end
end

function hcgcVoApi:getCellPos(cid)
    return self.cellTb[cid].sx, self.cellTb[cid].sy
end

function hcgcVoApi:delHideCell(cid, isShowEff)
    for k,v in pairs(self.hideCellTb) do
        if cid==v then 
            table.remove(self.hideCellTb, k)
            self.cellTb[cid].dragSp:setVisible(true)
            if cid%2==0 then
                tolua.cast(self.parent:getChildByTag(100000+cid),"CCSprite"):setVisible(true)
            end
            if isShowEff then
                self:showUnlockEff(cid)
            end
            return true
        end
    end
end

function hcgcVoApi:showUnlockEff(cid)
    local cInfo=self.cellTb[cid]
    local sp=G_addSp(self.parent, ccp(cInfo.cx, cInfo.cy), "hggc_cellBkg3.png", {anchorCcp=ccp(0.5,0.5),childNum=99999, opacity=0})
    G_addOneEff(self.parent, ccp(cInfo.cx, cInfo.cy), 20, "hcgc_unlockEff", {delay = 0.1, childNum=100000, isOne=true, isblend=false})
    local function removeFun( ... )
        if sp then
            sp:removeFromParentAndCleanup(true)
            sp=nil
        end
    end
    E_dealyFun(sp, 2, removeFun)
end

function hcgcVoApi:setCellShowBkg(bkg)
    self.cellShowBkg=bkg
end

-- 刷新格子背景大小
function hcgcVoApi:refreshCellBkg()
    local firstX,firstY,endX,endY
    for k,v in pairs(self.cellTb) do
        if self:cellIsHide(v.cId)==false then
            endX=v.sx
            endY=v.sy
            if firstX==nil then
                firstX=v.sx
                firstY=v.sy
            end
        end
    end
    self.cellShowBkg:setPosition(ccp(firstX-4, endY+4+self.cellW))
    self.cellShowBkg:setContentSize(CCSizeMake(endX-firstX+8+self.cellW, endY-firstY+8+self.cellW))
end

