acDbzbTab2=commonDialog:new()

function acDbzbTab2:new(tabFun)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.tabFun=tabFun
    return nc
end 

function acDbzbTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acDbzbTab2:initTableView()
    local vo=acDbzbVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et-3600*24)
    G_addLb(self.bgLayer,ccp(G_SW*0.5,G_SH-180),timeStr,25,{anchorCcp=ccp(0.5,0.5)})

    local paramTb={{},{},{}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, G_SH-180), 3, "ac_dbzb_tab2_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-50-205),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,50))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv

    G_addLb(self.bgLayer,ccp(G_SW*0.5, 25),getlocal("ac_dbzb_task_tips"),G_getLS(22,20),{anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
end

function acDbzbTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    local vo=acDbzbVoApi:getAcVo()
    return #vo.dailytask+1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_SW, 140)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acDbzbVoApi:getAcVo()
    local cfg=acDbzbVoApi:getAcCfg()

    local cellH=140
    local bkgSp=G_addSp(cell, ccp(G_SW*0.5, cellH), "ac_dbzb_tab2_cellBkg"..(idx==0 and 1 or 2)..".png", {anchorCcp=ccp(0.5,1)})
    local bw=G_getW(bkgSp)
    local bh=G_getH(bkgSp)

    local function gotoFun(tag)
        print("tag//////", tag)
        if tag==0 and self.tabFun then
             self.tabFun(0)
        else
            local tcfg=cfg.dailyTaskList[tag]
            G_goToDialog(tcfg.task, self.layerNum, true)
        end
    end

    local function drawFun(tag)
        local tcfg=cfg.dailyTaskList[tag]
        local buyNum=1
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acDbzbVoApi:updateData(sData.data.dbzb)
                FormatItem2(sData.data.dbzb.reward, true, true)
                if tcfg and tcfg.task=="hf" then
                    playerVoApi:setGems(playerVoApi:getGems()-tcfg.value*buyNum)
                end
                self:updateUI()
            end
        end
        if tag==0 then
            socketHelper:dbzb_circleReward(callback)
        else
            if tcfg.task=="hf" then
                local function useNumProps(num)
                    buyNum=num
                    socketHelper:dbzb_dailyReward(tag, num, callback)
                end
                -- G_checkGem(tcfg.value,getlocal("ac_lighttower_tab2_buy_tip",{tcfg.value}),self.layerNum,buyFun)
                local rd=FormatItem(tcfg.r)[1]
                local costTb = {}
                costTb["gem"] = tcfg.value
                local taskTb=acDbzbVoApi:getAllTaskInfo()
                G_showNewPropsBuyWithSliderSD(self.layerNum,getlocal("dialog_title_prompt"),rd,costTb,useNumProps,tcfg.limit-taskTb[tag].info[2],nil,nil)
            else
                socketHelper:dbzb_dailyReward(tag, nil, callback)
            end
        end
    end

    if idx==0 then
        local tInfo=vo.task --[循环任务在第几组, 循环任务在该组第几个, 循环任务进度, 循环任务是否领奖 0:未领奖]
        local tcfg=cfg.taskList[tInfo[1]][tInfo[2]]
        local curNum=tInfo[3]

        G_addLb(bkgSp,ccp(10, bh-15),getlocal("ac_dbzb_task_"..tcfg.task, {curNum, tcfg.value}),G_getLS(22,20),{anchorCcp=ccp(0,0.5)})
        local sx=10
        local rdTb = FormatItem(tcfg.r, true, true)
        for k,v in pairs(rdTb) do
            sx=sx+(k-1)*85
            local icon=G_addItem(bkgSp, self.layerNum, ccp(sx, 10), 80, v, {anchorCcp=ccp(0,0), touchNum=2, isShowNum=true, showFdj=true})
        end

        if acDbzbVoApi:isOver()==true then
            local btn=G_addBtn(bkgSp, self.layerNum, ccp(bw-20,20), getlocal("activity_ljczsjb_desc3"), "newUI_btn3.png", "newUI_btn3.png", gotoFun, {anchorCcp=ccp(1, 0)})
            btn:setEnabled(false)
        elseif curNum>=tcfg.value and tInfo[4]==0 then
            G_addBtn(bkgSp, self.layerNum, ccp(bw-20,20), getlocal("daily_scene_get"), "newUI_btn3.png", "newUI_btn3.png", drawFun, {childNum=9, anchorCcp=ccp(1, 0), tag=idx})
        else
            G_addBtn(bkgSp, self.layerNum, ccp(bw-20,20), getlocal("activity_heartOfIron_goto"), "newUI_btn1.png", "newUI_btn1.png", gotoFun, {childNum=9, anchorCcp=ccp(1, 0), tag=idx})
        end
    else
        local taskTb=acDbzbVoApi:getAllTaskInfo()
        local tInfo=taskTb[idx].info --[任务进度,任务领奖次数]
        local tcfg=taskTb[idx].cfg
        local tidx=tcfg.index
        local curNum=tInfo[1]
        local drawNum=tInfo[2]
        local limitNum=tcfg.limit
        local taskName=G_getTaskName(tcfg.task, {FormatNumber(curNum), FormatNumber(tcfg.value)})

        G_addLb(bkgSp,ccp(10, bh-15),taskName,G_getLS(22,20),{anchorCcp=ccp(0,0.5)})
        if limitNum then
            G_addLb(bkgSp,ccp(bw-10, bh-15),getlocal("ac_dbzb_task_limit", {limitNum-drawNum, limitNum}),G_getLS(22,20),{anchorCcp=ccp(1,0.5), fColor=drawNum>=limitNum and G_ColorRed})
        end

        local sx=10
        local rdTb = FormatItem(tcfg.r, true, true)
        for k,v in pairs(rdTb) do
            sx=sx+(k-1)*85
            local icon=G_addItem(bkgSp, self.layerNum, ccp(sx, 10), 80, v, {anchorCcp=ccp(0,0), touchNum=2, isShowNum=true, showFdj=true})
        end

        if acDbzbVoApi:isOver()==true then
            local btn=G_addBtn(bkgSp, self.layerNum, ccp(bw-20,20), getlocal("activity_ljczsjb_desc3"), "newUI_btn3.png", "newUI_btn3.png", gotoFun, {anchorCcp=ccp(1, 0)})
            btn:setEnabled(false)
        elseif drawNum>=limitNum then
            local btn=G_addBtn(bkgSp, self.layerNum, ccp(bw-20,20), getlocal("activity_hadReward"), "newUI_btn1.png", "newUI_btn1.png", gotoFun, {anchorCcp=ccp(1, 0), tag=tidx})
            btn:setEnabled(false)
        elseif curNum>=tcfg.value then
            G_addBtn(bkgSp, self.layerNum, ccp(bw-20,20), getlocal("daily_scene_get"), "newUI_btn3.png", "newUI_btn3.png", drawFun, {childNum=9, anchorCcp=ccp(1, 0), tag=tidx})
        elseif tcfg.task=="hf" then
            local btn=G_addBtn(bkgSp, self.layerNum, ccp(bw-20,20), getlocal("buy"), "newUI_btn2.png", "newUI_btn2.png", drawFun, {childNum=9, anchorCcp=ccp(1, 0), tag=tidx})
            G_addSp(btn, ccp(G_getW(btn)*0.5-10, G_getH(btn)+12), "IconGold.png", {anchorCcp=ccp(1,0.5), scale=1})
            G_addLb(btn, ccp(G_getW(btn)*0.5-5, G_getH(btn)+12), tcfg.value, 22, {anchorCcp=ccp(0,0.5), fColor=playerVoApi:getGems()<tcfg.value and G_ColorRed})
        else
            G_addBtn(bkgSp, self.layerNum, ccp(bw-20,20), getlocal("activity_heartOfIron_goto"), "newUI_btn1.png", "newUI_btn1.png", gotoFun, {childNum=9, anchorCcp=ccp(1, 0), tag=tidx})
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

function acDbzbTab2:updateUI()
    local vo = acDbzbVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acDbzbTab2:dispose()
    self.topSp = nil
end