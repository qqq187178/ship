--合成工厂
acZqjlVoApi={
    -- isInGuide = nil,
    
}

function acZqjlVoApi:getAcVo()
    return activityVoApi:getActivityVo("zqjl")
end

function acZqjlVoApi:getTimeStr()
    local str=""
    local vo=self:getAcVo()
    if vo then
        str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    end

    return str
end

function acZqjlVoApi:canReward()
    if self:getAcVo() and self:getAcVo().acCfg and self.dt and self.task1 then
        if self:taskIsOpen()==true then
            local vo=self:getAcVo()
            local cfg=self:getAcVo().acCfg.dailyTaskList
            local canOk=false
            for k,v in pairs(cfg) do
                local taskName,taskState=self:tab1TaskInfo(k, v.value)
                if taskState==2 then
                    canOk=true
                end
            end
            if canOk==true then
                return true
            end


            local allTaskList = self:getNtask()
            local cfg=vo.acCfg.taskList
            local canOk=true
            if SizeOfTable(allTaskList)<1 then
                canOk=false
            else
                for k,v in pairs(allTaskList) do
                    local tcfg=cfg[k]
                    if tcfg.needP==nil then
                        canOk=false
                        break
                    end
                    local needTb=FormatItem(tcfg.needP, true, true)
                    for j = 1, #needTb do
                        local hasNum=self:findCellNum(needTb[j].key)
                        local needNum=needTb[j].num
                        if hasNum<needNum then
                            canOk=false
                        end
                    end
                    if canOk==true then
                        break
                    end
                end
            end
            
            if canOk==true then
                return true
            end
        end
        if self:getShopIcon()==true then
            return true
        end
    end
    return false
end

function acZqjlVoApi:getPoolByCfg(cfg)
    return cfg.productPool
end

function acZqjlVoApi:getData(callBack)
    local acCfg=self:getAcVo().acCfg
    self.hNum=8
    self.lNum=7
    self.cellW=84
    self.storenum=acCfg.initStorage --当前仓库容量
    self.task2={} --任务列表
    self.props={} --合成的道具
    self.props2={} --获得的道具
    self.task1=0 --目标任务第几个
    self.limitlist={} --每日获取物品记录，用来判断超上限的
    self.shop={} --商店数据
    self.buyEneryNum=0 --今日购买体力次数
    self.reftime=0 --0点时间戳
    self.curGuid=1 --新手引导当前步骤
    -- self.hcTb={} --存储了所有合成的物品

    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.zqjl~=nil then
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

                self:initCacheData(sData.data.zqjl.info or {})

                self:refreshData(sData.data.zqjl)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:zqjl_update(nil, nil, onRequestEnd)
end

-- 用存储的数据初始化
function acZqjlVoApi:initCacheData(data)
    local acCfg=self:getAcVo().acCfg
    local cellInfoTb={}
    -- print("init........", data.isFirst)
    -- G_dayin(data)
    if data.isFirst==nil then
        self.hideCellTb=acCfg.intiLockCell
        self.eneryNum=acCfg.energyStore --当前体力
        self.eneryTime=0 --能量时间戳

        for k,v in pairs(acCfg.init) do
            self.cellTb[v.cell].pid=v.pid
            self.cellTb[v.cell].state=v.state
            self.cellTb[v.cell].throwNum=1
            if v.pid and acCfg.mergeProp[v.pid].productPool then
                self:addBoxInfo(self.cellTb[v.cell])
            end
        end

    else
        -- self.hcTb=data.hcTb
        self.hideCellTb=data.hideCellTb or {}
        self.eneryTime=data.eneryTime
        if self.eneryTime>base.serverTime then
            self.eneryTime=0
        end
        self.guidTb=data.guidTb or self.guidTb
        self.costHcNum=data.costHcNum or {}
        self.costEnery=data.costEnery or {}
        self.curGuid=data.curGuid or 1
        if data.eneryNum<acCfg.energyStore then
            local lTime=base.serverTime-data.eneryTime
            local getNum=math.floor(lTime/acCfg.energyCd)
            self.eneryNum=math.min(acCfg.energyStore, data.eneryNum+getNum)


            lTime=lTime%acCfg.energyCd
            self.eneryTime=base.serverTime-lTime
        else
            self.eneryNum=data.eneryNum
        end

        -- {cid, pid, state}
        for k,v in pairs(data.cellTb) do
            if type(v[2])~="string" then
                v={k}
            end
            self.cellTb[v[1]].pid=v[2]
            self.cellTb[v[1]].state=v[3]
            self.cellTb[v[1]].throwNum=v[4]
            
            if v[2] and acCfg.mergeProp[v[2]] and acCfg.mergeProp[v[2]].productPool then
                print("fjdsalfjdslfjsdaaaabbbbcccc", acCfg.mergeProp[v[2]].productPool)
                if acCfg.mergeProp[v[2]].productPool and #v<=4 then
                else
                    self:addBoxInfo(self.cellTb[v[1]], v)
                end
            end
        end

        self.props=data.props or {}

        if self.props then
            local plen = #self.props
            for i=plen,1,-1 do
                if self.props[i] and #self.props[i]==1 and self.props[i][1]==1 then
                    table.remove(self.props, i)
                end
            end
        end
    end
end

function acZqjlVoApi:setUpdateCurSpFun(updateCurSp)
    self.updateCurSp=updateCurSp
end

function acZqjlVoApi:getCurGuid()
    return self.curGuid
end

function acZqjlVoApi:setCurGuid(curGuid)
    self.curGuid = curGuid
end

-- 合成工厂任务是否开启
function acZqjlVoApi:taskIsOpen()
    if self.task1==-1 or self.task1==nil then
        return false
    end

    return true
end

function acZqjlVoApi:getEneryTime()
    return self.eneryTime
end

function acZqjlVoApi:setEneryTime(eneryTime)
    self.eneryTime=eneryTime
    if eneryTime>base.serverTime then
        self.eneryTime=0
    end
end

function acZqjlVoApi:getBag()
    return self.props
end

function acZqjlVoApi:setTask1(task1)
    self.task1=task1
end

-- 是否是当前任务需要的
function acZqjlVoApi:isCurTaskNeed(pid)
    local allTaskList = self:getNtask()
    local vo=self:getAcVo()
    local cfg=vo.acCfg.taskList
    for k,v in pairs(allTaskList) do
        local tcfg=cfg[k]
        if tcfg.needP==nil then
            break
        end
        local needTb=FormatItem(tcfg.needP, true, true)
        for k,v in pairs(needTb) do
            if v.key==pid then
                return true
            end
        end
    end

    return false
end

-- 查找棋盘上某个物品数量(非锁定状态)
function acZqjlVoApi:findCellNum(pid)
    local num=0
    for k,v in pairs(self.cellTb) do
        if v.pid==pid and v.state==1 and self:cellIsHide(v.cid)==false then
            num=num+1
        end
    end
    return num
end

-- 删除任务需要的格子
function acZqjlVoApi:delTaskCell(pid, num)
    for k,v in pairs(self.cellTb) do
        if v.pid==pid and v.state==1 then
            acZqjlVoApi:clearCell(v)
            num=num-1
            if num<1 then
                return
            end
        end
    end
end

function acZqjlVoApi:getCostEnery()
    local zeroTime=self:getZeroTime()
    return self.costEnery and self.costEnery[zeroTime] or 0
end

function acZqjlVoApi:getHcNum()
    local zeroTime=self:getZeroTime()
    return self.costHcNum and self.costHcNum[zeroTime] or 0
end

function acZqjlVoApi:addCostEnery()
    local zeroTime=self:getZeroTime()
    if self.costEnery==nil then
        self.costEnery={}
    end
    if self.costEnery[zeroTime]==nil then
        self.costEnery[zeroTime]=0
    end

    self.costEnery[zeroTime]=self.costEnery[zeroTime]+1
end

function acZqjlVoApi:getZeroTime()
    return playerVoApi:getUid()..G_getWeeTs(base.serverTime)
end

function acZqjlVoApi:addHcNum()
    local zeroTime=self:getZeroTime()
    if self.costHcNum==nil then
        self.costHcNum={}
    end
    if self.costHcNum[zeroTime]==nil then
        self.costHcNum[zeroTime]=0
    end

    self.costHcNum[zeroTime]=self.costHcNum[zeroTime]+1
end

-- 存储数据
function acZqjlVoApi:sendCacheData(isSend, callBack)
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
    tb.costHcNum=self.costHcNum
    tb.costEnery=self.costEnery
    tb.curGuid=self.curGuid
    --tb.isDel=self.isDel or 1

    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data and sData.data.zqjl then
            self:refreshData(sData.data.zqjl)
            if callBack then
                callBack()
            end
        end
    end


    if isSend==true then
        socketHelper:zqjl_update(tb, nil, onRequestEnd)
    else
        return tb, nil
    end
end

-- 获取货币数量
function acZqjlVoApi:getSp2Num()
    return self.sp2
end

function acZqjlVoApi:refreshData(data)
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

    
    if data.group then
        self.group=data.group --任务宝箱进度第几组
    end

    if data.gr then
        self.gr=data.gr --任务宝箱领取状态
    end

    if data.pc then
        local gIdx=self.group or 1
        local pIdx=0
        for k,v in pairs( (self.gr or {}) ) do
            if v>pIdx then
                pIdx=v
            end
        end
        local addNum=0
        if pIdx>0 then
            local vo=self:getAcVo()
            addNum=vo and vo.acCfg and vo.acCfg.progressList[gIdx] and vo.acCfg.progressList[gIdx][pIdx] and vo.acCfg.progressList[gIdx][pIdx].nums or 0
        end
        self.pc=data.pc+addNum --任务宝箱进度，当前值
    end

    if data.ntask then
        self.ntask=data.ntask --任务
    end
    if data.dt then
        self.dt=data.dt
    end
end

function acZqjlVoApi:disPose()
    self.cellTb=nil
    self.sp2=nil
    
    self.storenum=nil
    self.buyenergy=nil
    self.reftime=nil
    self.shop1=nil
    self.shop2=nil
    self.shop3=nil
    self.group=nil
    self.pc=nil
    self.gr=nil
    self.ntask=nil
    self.dt=nil
end

-- 0未完成 1已领取 2可领取
function acZqjlVoApi:tab1TaskInfo(key, maxNum)
    local curNum=0
    if key=="dt"..1 then
        curNum=acZqjlVoApi:getCostEnery()
    elseif key=="dt"..2 then
        curNum=self.dt.dt2[1]
    elseif key=="dt"..3 then
        curNum=acZqjlVoApi:getHcNum()
    end
    local taskState=self.dt[key][2]
    if taskState==1 then
    elseif curNum>=maxNum then
        taskState=2
    else
        taskState=0
    end
    curNum=math.min(maxNum, curNum)
    local taskName=getlocal("acZqjl_tab1_task"..key, {curNum, maxNum})
    return taskName,taskState
end

function acZqjlVoApi:getGroup()
    return self.group or 1
end

function acZqjlVoApi:getPc()
    return self.pc or 0
end

function acZqjlVoApi:getGr()
    return self.gr or {}
end

function acZqjlVoApi:getNtask()
    return self.ntask or {}
end

function acZqjlVoApi:getShopIcon()
    if self:getAcVo() and self:getAcVo().acCfg then
        local acCfg=self:getAcVo().acCfg
        local isShow = self.showShopIcon or false
        if isShow then
            return true
        elseif self.shop1 then
            for k,v in pairs(self.shop1.s) do
                if v==0 then
                    local costCfg=acCfg.shopList[1][k].costGems or acCfg.shopList[1][k].costRes
                    local costNum=costCfg[1]
                    if costNum==0 then
                        return true
                    end
                end
            end
        end
    end
    return false
end

function acZqjlVoApi:hideShopIcon()
    self.showShopIcon=false
end

function acZqjlVoApi:getBuyEneryNum()
    return self.buyEneryNum
end

function acZqjlVoApi:getShopTb()
    return self.shop1,self.shop2,self.shop3
end

function acZqjlVoApi:getCurTask1Idx()
    return self.task1 or 0
end


function acZqjlVoApi:setFullStep(fullStep)
    self.fullStep=fullStep
end

function acZqjlVoApi:getFullStep()
    return self.fullStep
end

function acZqjlVoApi:IsFull()

    for k,v in pairs(self.cellTb) do
        if v.pid==nil then
            return false
        end
    end

    return true
end

-- 目标任务是否全部完成
function acZqjlVoApi:task1_isOver()
    if self.task1==-1 then
        return true
    else
        return false
    end
end

function acZqjlVoApi:getTask2()
    return self.task2
end

-- 所有任务是否完成
function acZqjlVoApi:task2_isOver()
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

function acZqjlVoApi:getEneryNum()
    return self.eneryNum or 0
end

function acZqjlVoApi:setEneryNum(eneryNum)
    local acCfg=self:getAcVo().acCfg
    self.eneryNum=math.max(0, eneryNum)
    if self.eneryTime==0 and self.eneryNum<acCfg.energyStore then
        self.eneryTime=base.serverTime
    elseif self.eneryNum>=acCfg.energyStore then
        self.eneryTime=0
    end
end

-- 获取限制道具已经获取的数量
function acZqjlVoApi:getLimitItemNum(pid)
    return self.limitlist[pid] or 0
end

-- 替换某个格子数据
function acZqjlVoApi:editCellInfo(cid, cInfo)
    self.cellTb[cid].pid=cInfo.pid
    self.cellTb[cid].state=cInfo.state
    self.cellTb[cid].throwNum=cInfo.throwNum
    self.cellTb[cid].boxInfo=cInfo.boxInfo
    -- self.cellTb[cid].dragSp:setTag(cid)
end

-- 交换格子内容
function acZqjlVoApi:exchangeCellInfo(cId1, cId2)
    local cInfo1=G_clone(self.cellTb[cId1])
    local cInfo2=self.cellTb[cId2]

    self:editCellInfo(cId1, cInfo2)
    self:editCellInfo(cId2, cInfo1)
end

-- 清空格子数据
function acZqjlVoApi:clearCellInfo(cell)
    print("clear....", cell.cId)
    cell.pid=nil
    cell.state=nil
    cell.clockSp=nil
    cell.dragSp=nil
    cell.boxInfo=nil
    cell.throwNum=1
end

-- 清空格子
function acZqjlVoApi:clearCell(cell)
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
function acZqjlVoApi:initDragCell(parent)
    self.parent=parent

    for k,v in pairs(self.cellTb) do
        acZqjlVoApi:addDragCell(v)
    end
end

-- 从背包添加物品到棋盘格
function acZqjlVoApi:addCellByBag(infoTb)
    local acCfg=self:getAcVo().acCfg
    for k,v in pairs(self.cellTb) do
        if v.pid==nil then
            self.cellTb[k].pid=infoTb[2]
            self.cellTb[k].state=infoTb[3]
            self.cellTb[k].throwNum=infoTb[4] or 1

            local isAdd=true
            local cfg=acCfg.mergeProp[self.cellTb[k].pid]
           if cfg and cfg.putProp then
                if #infoTb<=4 then
                    isAdd=false
                end
            end
            if isAdd==true then
                infoTb[8]=base.serverTime
                self:addBoxInfo(self.cellTb[k], infoTb)
            end
            self:addDragCell(self.cellTb[k])
            return true,self.cellTb[k]
        end
    end
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_main_tips_no_space"),30)
    return false
end

-- 添加物品到棋盘格
function acZqjlVoApi:addCell(pid, state)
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
function acZqjlVoApi:nullCellNum()
    local tb = {}
    for k,v in pairs(self.cellTb) do
        if v.pid==nil then
            table.insert(tb, k)
        end
    end
    return #tb
end

-- 添加物品到棋盘格
function acZqjlVoApi:addCellByPosId(pid, id, state)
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

function acZqjlVoApi:clearCellSp()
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

function acZqjlVoApi:checkTaskOk()
    for k,v in pairs(self.cellTb) do
        local cInfo=v
        local dragSp=v.dragSp
        if cInfo and dragSp and cInfo.state==1 then
            local sp=tolua.cast(dragSp:getChildByTag(2222),"CCSprite")
            if self:isCurTaskNeed(cInfo.pid) and sp==nil then
                G_addSp(dragSp, ccp(cInfo.cw*0.5, cInfo.cw*0.5), "zqjl_ok.png", {anchorCcp=ccp(0.5,0.5), tag=2222})
            elseif self:isCurTaskNeed(cInfo.pid)==false and sp then
                sp:stopAllActions()
                sp:removeFromParentAndCleanup(true)
                sp=nil
            end
        end
    end
    
end

function acZqjlVoApi:addDragCell(cInfo, hideShowEff)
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
        local allChildNum=acZqjlVoApi:getAllChildNum()
        local cw=acZqjlVoApi:getDragCellW()
        local childNum=allChildNum-cInfo.cId
        local dragSp=G_addScale9Sp(parent, ccp(cInfo.cx, cInfo.cy), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(cw, cw), {anchorCcp=ccp(0.5,0.5), opacity=0, tag=cInfo.cId, childNum=childNum} )
        cInfo.dragSp=dragSp

        -- test --
        local acCfg=self:getAcVo().acCfg
        cInfo.dragSp:setScale(acCfg.mergeProp[cInfo.pid].picRate or 1)

        local pic="zqjl_icon_"..cInfo.pid..".png"
        if cInfo.state==3 then
            pic="acZqjl_icon_def.png"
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

        -- local lvBkg=G_addScale9Sp(dragSp, ccp(0,0), "ac_common_bkg.png", CCRect(1, 1, 1, 1), CCSizeMake(cw,cw), {anchorCcp=ccp(0,0), opacity=120} )
        -- local testLb=G_addWrapLb(dragSp, G_getC(dragSp), cInfo.pid, 18, 80, {anchorCcp=ccp(0.5,0.5), tag=999})

        if cInfo.state==2 then
            G_addSp(cInfo.dragSp, ccp(cInfo.cw*0.5, cInfo.cw*0.5), "zqjl_cellMask.png", {anchorCcp=ccp(0.5,0.5), tag=888})
            
            -- G_addScale9Sp(dragSp, ccp(0,0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(cw, cw), {anchorCcp=ccp(0,0), opacity=180, tag=888} )
            -- testLb:setString(cInfo.pid.."不可动")
        elseif cInfo.state==1 then
            -- 可收获
            local acCfg=self:getAcVo().acCfg
            local cfg=acCfg.mergeProp[cInfo.pid]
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
print("add....", cInfo.pid)
        self:checkEff(cInfo)

        return dragSp
    end
end

-- 刷新棋盘特定格子内容
-- function acZqjlVoApi:updateCell(cellTb)
--     self.updateCellTb={}
--     for k,v in pairs(cellTb) do
--         self.updateCellTb[k]=self.cellTb[v]
--     end

--     eventDispatcher:dispatchEvent("event.hcgc.updateCell")
-- end

function acZqjlVoApi:addBoxInfo(cInfo, addInfo)
    -- 没数据说明时候第一次
    local boxInfo={}
    local acCfg=self:getAcVo().acCfg
    local cfg=acCfg.mergeProp[cInfo.pid]

    if cfg.productPool==nil then
        do return end
    end
    if addInfo and type(addInfo[7])=="userdata" then
        addInfo[7]=0
    end
    if cfg.putProp then
        if addInfo and #addInfo>4 then
            
            if type(addInfo[5])=="userdata" or type(addInfo[6])=="userdata" or type(addInfo[7])=="userdata" or type(addInfo[8])=="userdata" then
                do return end
            end
            if addInfo and #addInfo==6 and addInfo[5]==0 then
                do return end
            end
        elseif cInfo.boxInfo==nil then
            do return end
        end
    end

    boxInfo.maxGetNum=cfg.productLimit --次级产物存量上限

    if addInfo==nil then
        boxInfo.canGetNum=cfg.initProductNums or 0 --初始获得时次级产物数量；
        boxInfo.getNum=cInfo.throwNum or 1 --当前第几次获得
        if cfg.productCd then
            boxInfo.getNum = math.min(boxInfo.getNum, #cfg.productCd)
            if acZqjlGuide:isStep8()==true then
                boxInfo.curCd=2
            else
                boxInfo.curCd=cfg.productCd[boxInfo.getNum] --产出次级产物cd
            end
            boxInfo.curAdd=cfg.productAdd[boxInfo.getNum]
        end
    else
        -- {k, v.pid, v.state, v.canGetNum, v.getNum, v.curCd, v.time}
        local mTime=addInfo[8] and base.serverTime-addInfo[8] or nil --刚打开界面的时候，根据时间差计算获得物品cd
        local preCd=addInfo[7] --产出次级产物cd
        local getNum=addInfo[6] --当前第几次获得
        local canGetNum=addInfo[5] --获得时次级产物数量；
        local totalNum=addInfo[9] --一共获得了多少

        while preCd and mTime and mTime>0 do
            -- 是否过了当前cd
            if mTime>preCd then
                mTime=mTime-preCd
                
                local addNum=cfg.productAdd[getNum] or cfg.productAdd[#cfg.productAdd]
                getNum=getNum+1
                if getNum>#cfg.productCd then
                    getNum=1
                    if cfg.putProp then
                        getNum=#cfg.productCd
                    end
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
        boxInfo.totalNum=totalNum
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

function acZqjlVoApi:getUpdateCellTb()
    return self.updateCellTb
end

-- 背包当前空间
function acZqjlVoApi:getBagCellNum()
    return self.storenum
end

function acZqjlVoApi:setBagCellNum(storenum)
    self.storenum=storenum
end

-- 获取背包
function acZqjlVoApi:getBag()
    return self.props
end

-- 获取背包2
function acZqjlVoApi:getBag2()
    return self.props2
end

function acZqjlVoApi:getCellCacheTb(k, v)
    -- if k<10 then
    --     return {k,"p306",1,2}
    -- elseif k<20 then
    --     return {k, "p405", 1}
    -- end
    if v.boxInfo then
        if v.boxInfo.curCd then
            return {k, v.pid, v.state, v.throwNum or 1, v.boxInfo.canGetNum, v.boxInfo.getNum, v.boxInfo.curCd, v.boxInfo.time, v.boxInfo.totalNum}
        else
            return {k, v.pid, v.state, v.throwNum or 1, v.boxInfo.canGetNum, v.boxInfo.getNum, nil, nil, nil}
        end
    else
        if v.pid and v.state then
            return {k, v.pid, v.state, v.throwNum}
        else
            return {k, v.pid, v.state}
        end
    end
end

-- 背包添加物品 props={{id,num}, {}}
function acZqjlVoApi:addBag(cInfo)
    local v=G_clone(cInfo)
    local infoTb=self:getCellCacheTb(1, v)
    table.insert(self.props, infoTb)
end

-- 背包删除物品 props={{id,num}, {}}
function acZqjlVoApi:removeBag(pid, idx)
    table.remove(self.props, idx)
    -- for k,v in pairs(self.props) do
    --     if v[2]==pid then
    --         table.remove(self.props, k)
    --         return
    --     end
    -- end
end

function acZqjlVoApi:getCInfoByPid(pid)
    for k,v in pairs(self.cellTb) do
        if v.pid==pid then
            return v
        end
    end
end

-- 放入背包
function acZqjlVoApi:pushBag(cid)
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
function acZqjlVoApi:unLockCell(cell)
    cell.state=1
    self:zzwEff(cell)
end

-- 检查是否可以合成
function acZqjlVoApi:canHC(pid)
    local acCfg=self:getAcVo().acCfg
    local needChapterNum=acCfg.mergeProp[pid].unlockFactor
    if needChapterNum then
        local curChapterNum=checkPointVoApi:getUnlockChapterNum()
        if curChapterNum<needChapterNum then
            acZqjlVoApi:showCellLockPanel(3, pid)
            return false
        end
    end
    return true
end

-- 检查移动到当前位置触发的事件
function acZqjlVoApi:canHC2(bkgRect, dragId, posTb, clkCidTb, callFun)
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
            local acCfg=self:getAcVo().acCfg
            local newPid=acCfg.mergeProp[oldCell.pid].upPid
            if oldPid==dragCell.pid and newPid then
                return true, oldCell
            end
        end
    end
    return false
end

-- 检查移动到当前位置触发的事件
function acZqjlVoApi:checkMove(bkgRect, dragId, posTb, clkCidTb, callFun)
    local dragCell=self.cellTb[dragId]

    
    local spRect=dragCell.rect
    local cid, hNum, lNum=self:getCidByPos(posTb)
    local oldCell=self.cellTb[cid]

    local isMove=true
    
    if clkCidTb~=nil and cid~=clkCidTb[2] then
        isMove=false
    end
    local acCfg=self:getAcVo().acCfg
    -- 是否在棋盘格内
    if self:cellIsHide(cid)==false and isMove==true and cid>0 and cid<=self.hNum*self.lNum and (oldCell.state==nil or oldCell.state~=3) and dragId~=cid then
        
        local oldPid=oldCell.pid
        local oldCfg=acCfg.mergeProp[oldPid]
        if oldPid then
            local newPid=acCfg.mergeProp[oldCell.pid].upPid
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
                    self:addHcNum()
                    -- 显示合成后的
                    oldCell.pid=acCfg.mergeProp[oldCell.pid].upPid
                    -- self.hcTb[oldCell.pid]=1
                    self:addBoxInfo(oldCell)
                    -- oldCell.dragSp=self:addDragCell(oldCell)
                    if oldCfg.putProp then
                        oldCell.boxInfo=nil
                        oldCell.throwNum = 1
                    end

                    self:unLockCell(oldCell)
                    self:clearCellInfo(dragCell)

                    local pType=acCfg.mergeProp[oldCell.pid].pType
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

            elseif oldCfg.putProp and dragCell.pid==oldCfg.putProp and oldCell.boxInfo==nil and oldCell.state==1 then
                oldCell.boxInfo={}
                self:addBoxInfo(oldCell)
                oldCell.throwNum=oldCell.throwNum or 0
                oldCell.throwNum=math.min(oldCell.throwNum+1, #oldCfg.productCd)
                self:clearCell(dragCell)
                if callFun then
                    callFun()
                end
                self:showEff_throw(oldCell)
            elseif oldCell.state==1 then
                print("交换")
                self:exchangeCellInfo(cid, dragId)
                
                -- print("pre...", dragId, self.cellTb[dragId].dragSp, self.cellTb[dragId].dragSp:getTag())
                -- print("pre...2", cid, self.cellTb[cid].dragSp, self.cellTb[cid].dragSp:getTag())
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

function acZqjlVoApi:getTaskName(tCfg)
    local parmTb={}
    if tCfg.type==3 then
        parmTb={getlocal(tankCfg[tonumber(RemoveFirstChar(tCfg.troop))].name)}
    end
    return getlocal("hcgc_task1_name"..tCfg.type, parmTb)
end

-- 根据坐标计算在棋盘哪个格子内
function acZqjlVoApi:getCidByPos(posTb)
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
function acZqjlVoApi:getDragInfo(x,y)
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

function acZqjlVoApi:showDialog(layerNum, closeCallFunc)
    local function callFun()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acZqjlDialog"
        local td=acZqjlDialog:new(closeCallFunc)
        local tbArr={}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("airship_build_name"),true,layerNum+1)
        sceneGame:addChild(dialog,layerNum)
    end
    self:getData(callFun)
end

function acZqjlVoApi:getCellList()
    return self.cellTb
end

-- 可拖拽的容器信息
function acZqjlVoApi:getDragCellData()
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
function acZqjlVoApi:getHLById(id)
    local hNum=math.ceil(id/self.lNum)
    local lNum=id%self.lNum
    if lNum==0 then
        lNum=self.lNum
    end
    return lNum,hNum
end

-- 棋盘格所有东西的层级上限
function acZqjlVoApi:getAllChildNum()
    return 1000
end

-- 可拖拽的单元格宽度
function acZqjlVoApi:getDragCellW()
    return self.cellW
end

function acZqjlVoApi:getCellTbByType(pType)
    local acCfg=self:getAcVo().acCfg
    local allTb=acCfg.mergeProp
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
function acZqjlVoApi:showInfoPanel(layerNum)
  require "luascript/script/game/scene/gamedialog/hcgc2/acZqjlInfoPanel"
  local sd=acZqjlInfoPanel:new()
  sd:init(layerNum+1)
end

-- 物品详情界面
function acZqjlVoApi:showCellInfoPanel(layerNum, pid, callFun)
  require "luascript/script/game/scene/gamedialog/hcgc2/acZqjlCellInfoPanel"
  local sd=acZqjlCellInfoPanel:new()
  sd:init(layerNum+1, pid, callFun)
end

-- 背包界面
function acZqjlVoApi:showBagPanel(layerNum)
  require "luascript/script/game/scene/gamedialog/hcgc2/acZqjlBagPanel"
  local sd=acZqjlBagPanel:new()
  sd:init(layerNum+1)
end

-- 商店界面
function acZqjlVoApi:showShopPanel(layerNum)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:refreshData(sData.data.zqjl)
            require "luascript/script/game/scene/gamedialog/hcgc2/acZqjlShopPanel"
            local sd=acZqjlShopPanel:new()
            sd:init(layerNum+1)
        end
    end
    local tb, taskInfo=self:sendCacheData()
    socketHelper:zqjl_shop(tb, taskInfo, onRequestEnd)
end

-- 任务界面
function acZqjlVoApi:showTaskPanel(layerNum, callBack, unlockEffFun)
  require "luascript/script/game/scene/gamedialog/hcgc2/acZqjlTaskPanel"
  local sd=acZqjlTaskPanel:new()
  sd:init(layerNum+1, callBack, unlockEffFun)
end

-- 购买能量界面
function acZqjlVoApi:showBuyEneryPanel(layerNum, callBack)
  require "luascript/script/game/scene/gamedialog/hcgc2/acZqjlBuyEneryPanel"
  local sd=acZqjlBuyEneryPanel:new()
  sd:init(layerNum+1, callBack)
end

-- 购买货币界面
function acZqjlVoApi:showBuySp2Panel(layerNum, callBack)
  require "luascript/script/game/scene/gamedialog/hcgc2/acZqjlBuySp2Panel"
  local sd=acZqjlBuySp2Panel:new()
  sd:init(layerNum+1, callBack)
end

-- 合成失败解锁界面
function acZqjlVoApi:showCellLockPanel(layerNum, pid)
  require "luascript/script/game/scene/gamedialog/hcgc2/acZqjlCellLockPanel"
  local sd=acZqjlCellLockPanel:new()
  sd:init(layerNum+1, pid)
end

function acZqjlVoApi:showEff_throw(cInfo)
    local qSp=G_addSp(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), "acZqjl_effSp.png", {anchorCcp=ccp(0.5,0.5), opacity=0, tag=2066})

    local function removeEff()
        if cInfo and cInfo.dragSp then
            local sp=tolua.cast(cInfo.dragSp:getChildByTag(2066),"CCSprite")
            if sp then
                sp:stopAllActions()
                sp:removeFromParentAndCleanup(true)
                sp=nil
            end
        end
    end
    E_fadeIn(qSp, 1)
    E_fadeOut(qSp, 1, removeEff, 1)
    E_rotateTo(qSp, -720, 2)
end

function acZqjlVoApi:showEff_huXi(cInfo)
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
function acZqjlVoApi:checkEff(cInfo)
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
    local acCfg=self:getAcVo().acCfg
    local cfg=acCfg.mergeProp[cInfo.pid]
    if (cInfo.boxInfo and cInfo.boxInfo.canGetNum) or cfg.putProp then
        --可产出
        if cInfo.boxInfo and cInfo.boxInfo.canGetNum>0 and cInfo.dragSp:getChildByTag(2000)==nil then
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
        elseif ((cfg.putProp and cInfo.boxInfo==nil)  or cInfo.boxInfo.canGetNum<1) and cInfo.dragSp:getChildByTag(2000)~=nil then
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
    elseif (cfg.getR or cfg.speedUp) and cInfo.dragSp:getChildByTag(2000)==nil then
        local playTb={1,2,3,4,5,6,7}
        for i=1,30 do
            table.insert(playTb, 8)
        end
        G_addOneEff(cInfo.dragSp, ccp(cInfo.cw*0.5,cInfo.cw*0.5), 37, "hcgc_eff_d", {playTb=playTb, anchorCcp=ccp(0.5,0.5), tag=2000, scale=0.8, blendInfo={GL_SRC_ALPHA, GL_ONE}})     
   end
end

-- 呼吸特效，图标和选中框
function acZqjlVoApi:eff_select_huXi(cInfo, selectSp)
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
function acZqjlVoApi:findCanHcEff()
    if self.cellTb==nil then
        return
    end

    local acCfg=self:getAcVo().acCfg
    for k,v in pairs(self.cellTb) do
        for m,n in pairs(self.cellTb) do
            if self:cellIsHide(v.pid)==false and self:cellIsHide(n.pid)==false then
                if v.pid and n.pid and not(v.h==n.h and v.l==n.l) and v.pid==n.pid and v.state~=3 and n.state~=3 and (v.state==1 or n.state==1) and acCfg.mergeProp[v.pid] and acCfg.mergeProp[v.pid].upPid~=nil then
                    self:eff_select_huXi(v)
                    self:eff_select_huXi(n)
                    return
                end
            end
        end
    end
end

-- 输出特效
function acZqjlVoApi:outPutEff(startCell, targetCell)
    local tSp=tolua.cast(targetCell.dragSp:getChildByTag(1136),"CCSprite")
    targetCell.dragSp:setPosition(startCell.cx, startCell.cy)
    -- targetCell.dragSp:setVisible(false)

    local function showEffFun()
        if targetCell and targetCell.dragSp then
            G_addOneEff(targetCell.dragSp, ccp(G_getW(targetCell.dragSp)*0.5, G_getH(targetCell.dragSp)*0.5), 6, "hcgc_eff_a", {delay = 0.08, anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        end
    end
    local disNum=G_getDistance(startCell.cx, startCell.cy, targetCell.cx, targetCell.cy)
    local mx,my=G_moveXY(startCell.cx, startCell.cy, targetCell.cx, targetCell.cy, disNum*0.5)
    local r=getR(ccp(startCell.cx, startCell.cy), ccp(targetCell.cx, targetCell.cy))
    local tx,ty=G_moveXY2(mx, my, -1*r, disNum*0.5)
    local acArr = CCArray:create()
    local bezier=ccBezierConfig()
    bezier.controlPoint_1=ccp(tx,ty)
    bezier.controlPoint_2=ccp(tx,ty)
    bezier.endPosition=ccp(targetCell.cx, targetCell.cy)

    local bezierForward=CCBezierTo:create(0.2, bezier)
    local callFunc=CCCallFunc:create(showEffFun)
    acArr:addObject(bezierForward)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    targetCell.dragSp:runAction(seq)

    E_fadeIn(tSp, 0.1)
end

function acZqjlVoApi:outPutEff_bag(cInfo, bagRect)
    local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=acZqjlVoApi:getDragCellData()
    local sx=bkgX+bagRect.x+150
    local sy=bagRect.y+bagRect.h*0.5-(bkgY-bkgH)
    cInfo.dragSp:setPosition(sx, sy)

    local tSp=tolua.cast(cInfo.dragSp:getChildByTag(1136),"CCSprite")
    local allChildNum=acZqjlVoApi:getAllChildNum()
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
function acZqjlVoApi:zzwEff(cInfo)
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
function acZqjlVoApi:flyEff(cInfo, callBack)
    local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=self:getDragCellData()
    local acCfg=self:getAcVo().acCfg
    local flyItem=FormatItem(acCfg.mergeProp[cInfo.pid].getR)[1]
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
        flyItem.pic="zqjl_icon_"..cInfo.pid..".png"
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
    local allChildNum=acZqjlVoApi:getAllChildNum()+10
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

function acZqjlVoApi:taskHasDraw(needTb)
    local state1=true

    for k,v in pairs(needTb) do
        local curNum=self:findCellNum(v.key)
        if curNum<v.num then
            state1=false
        end
    end
    return state1
end

-- 是否开启第二个任务页签
function acZqjlVoApi:isStartTaskTab2()
   return true
end

function acZqjlVoApi:cellIsHide(cid)
    -- for k,v in pairs(self.hideCellTb) do
    --     if cid==v then 
    --         return true
    --     end
    -- end
    return false
end

function acZqjlVoApi:checkDelCell()
    
end

function acZqjlVoApi:getCellPos(cid)
    return self.cellTb[cid].sx, self.cellTb[cid].sy
end

function acZqjlVoApi:delHideCell(cid, isShowEff)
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

function acZqjlVoApi:showUnlockEff(cid)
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

function acZqjlVoApi:setCellShowBkg(bkg, maskBkg)
    self.cellShowBkg=bkg
    self.maskBkg=maskBkg
end

-- 刷新格子背景大小
function acZqjlVoApi:refreshCellBkg()
    -- local firstX,firstY,endX,endY
    -- for k,v in pairs(self.cellTb) do
    --     if self:cellIsHide(v.cId)==false then
    --         endX=v.sx
    --         endY=v.sy
    --         if firstX==nil then
    --             firstX=v.sx
    --             firstY=v.sy
    --         end
    --     end
    -- end
    -- local bw=endX-firstX+8+self.cellW
    -- local bh=endY-firstY+8+self.cellW
    -- self.cellShowBkg:setPosition(ccp(firstX-6, endY+6+self.cellW))
    -- self.cellShowBkg:setContentSize(CCSizeMake(bw,bh))

    -- self.maskBkg:setPosition(ccp(firstX, endY+self.cellW))
    -- self.maskBkg:setScaleX((bw-12)/G_getW(self.maskBkg))
    -- self.maskBkg:setScaleY((bh-12)/G_getH(self.maskBkg))
end

