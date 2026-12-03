acCszxTab2 = {}

function acCszxTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acCszxTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acCszxTab2:initTableView()
    local vo = acCszxVoApi:getAcVo()
    local cfg = acCszxVoApi:getCfg()

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.et)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-180),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW-50, G_SH-180), 4, "ac_cszx_info",{anchorCcp=ccp(0.5,0.5)})

    self.jjBg1 = G_addScale9Sp(self.bgLayer,ccp(G_SW/2,G_SH-300),"ac_common_infoBkg2.png",CCRect(0,0,0,0),CCSizeMake(600,250),{anchorCcp=ccp(0.5,0.5)})
    self.jjBg2 = G_addScale9Sp(self.bgLayer,ccp(G_SW/2,150),"ac_common_infoBkg2.png",CCRect(0,0,0,0),CCSizeMake(600,250),{anchorCcp=ccp(0.5,0.5)})
    self.jjBg1:setOpacity(0)
    self.jjBg2:setOpacity(0)
    self.jjBg1:setTouchPriority(-(self.layerNum)*20-5)
    self.jjBg2:setTouchPriority(-(self.layerNum)*20-5)

    self.curJjbg = 1
    self.othJjbg = 2
    if vo and vo.buyed and vo.buyed[2] == 1 and vo.buyed[1] == 0 then
        self.curJjbg = 2
        self.othJjbg = 1
    end
    local jj1 = cfg.indexList[self.curJjbg]
    local jj2 = cfg.indexList[self.othJjbg]

    G_addSp(self.jjBg1,ccp(320,125),"ac_cszx_flag"..self.curJjbg..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(self.jjBg1,ccp(235,180),getlocal("ac_cszx_jjDesc"..self.curJjbg),G_getLS(20,16),380,{anchorCcp=ccp(0,0.5)})
    G_addSp(self.jjBg1,ccp(240,120),"ac_cszx_num_9.png",{anchorCcp=ccp(0,0.5)})
    G_addWrapLb(self.jjBg1,ccp(270,120),getlocal("ac_cszx_jjDesc3"),G_getLS(22,18),150,{anchorCcp=ccp(0,0.5)})

    local buyFunc = function()
        local price = cfg.indexList[self.curJjbg].chargeSectionCN
        if G_isGermony() == true then
            price = cfg.indexList[self.curJjbg].chargeSectionDE
        end
        local parStr=(zgmatchCfg.cszx+price-1).."_"..self.curJjbg
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack()
                G_closeAllCommonDialog()
            end
            socketHelper:cszx_testCharge(parStr,callBack)
            ----- 直购测试接口 --------
        else
            G_gotoPay(price,parStr,self.layerNum)
            G_closeAllCommonDialog()
        end
    end
    local index = cfg.indexList[self.curJjbg].chargeSectionCN
    if G_isGermony() == true then
        index = cfg.indexList[self.curJjbg].chargeSectionDE
    end
    local moneyNum,mType = G_getMoneyName(index)
    local buyBtn,buyBtnMenu,buyBtnStr = G_addBtn(self.jjBg1,self.layerNum+2,ccp(500,120),getlocal("ac_dybjj_lb1",{moneyNum,mType}),"newUI_btn1.png","newUI_btn1.png",buyFunc,{anchorCcp=ccp(0.5,0.5)})
    if vo and vo.buyed and vo.buyed[self.curJjbg] == 1 then
        buyBtnStr:setString(getlocal("ac_cszx_yjs"))
        buyBtn:setEnabled(false)
    end

    local taskNum = #vo.taskList[self.curJjbg]
    local jdlb = G_addWrapLb(self.jjBg1,ccp(120,50),getlocal("ac_cszx_dqjd",{vo.taskList[self.curJjbg][taskNum][1]}),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5)})

    local buffLb = G_addWrapLb(self.jjBg1,ccp(420,60),getlocal("ac_cszx_buffStr"..self.curJjbg..(vo.buyed[self.curJjbg]>0 and "_yjs" or ""),{cfg.gemReduce*100})..(self.curJjbg == 1 and "%" or ""),G_getLS(20,16),370,{anchorCcp=ccp(0.5,0.5)})
    if vo.buyed[self.curJjbg]>0 then
        buffLb:setColor(G_ColorBlue)
    end
    
    local changeFun = function()
        self:changeJj(true)
    end
    -- G_addSp(self.jjBg2,ccp(150,125),"ac_cszx_flag"..self.othJjbg..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addBtn(self.jjBg2,self.layerNum+2,ccp(320,125),"","ac_cszx_flag"..self.othJjbg..".png","ac_cszx_flag"..self.othJjbg..".png",changeFun,{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(self.jjBg2,ccp(235,180),getlocal("ac_cszx_jjDesc"..self.othJjbg),G_getLS(20,16),380,{anchorCcp=ccp(0,0.5)})
    G_addSp(self.jjBg2,ccp(240,120),"ac_cszx_num_9.png",{anchorCcp=ccp(0,0.5)})
    G_addWrapLb(self.jjBg2,ccp(270,120),getlocal("ac_cszx_jjDesc3"),G_getLS(22,18),150,{anchorCcp=ccp(0,0.5)})

    local buyFunc = function()
        local price = cfg.indexList[self.othJjbg].chargeSectionCN
        if G_isGermony() == true then
            price = cfg.indexList[self.othJjbg].chargeSectionDE
        end
        local parStr=(zgmatchCfg.cszx+price-1).."_"..self.othJjbg
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack()
                G_closeAllCommonDialog()
            end
            socketHelper:cszx_testCharge(parStr,callBack)
            ----- 直购测试接口 --------
        else
            G_gotoPay(price,parStr,self.layerNum)
            G_closeAllCommonDialog()
        end
    end
    local index = cfg.indexList[self.othJjbg].chargeSectionCN
    if G_isGermony() == true then
        index = cfg.indexList[self.othJjbg].chargeSectionDE
    end
    local moneyNum,mType = G_getMoneyName(index)
    local buyBtn,buyBtnMenu,buyBtnStr = G_addBtn(self.jjBg2,self.layerNum+2,ccp(500,120),getlocal("ac_dybjj_lb1",{moneyNum,mType}),"newUI_btn1.png","newUI_btn1.png",buyFunc,{anchorCcp=ccp(0.5,0.5)})
    if vo and vo.buyed and vo.buyed[self.othJjbg] == 1 then
        buyBtnStr:setString(getlocal("ac_cszx_yjs"))
        buyBtn:setEnabled(false)
    end

    local taskNum = #vo.taskList[self.othJjbg]
    local jdlb = G_addWrapLb(self.jjBg2,ccp(120,50),getlocal("ac_cszx_dqjd",{vo.taskList[self.othJjbg][taskNum][1]}),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5)})

    local buffLb = G_addWrapLb(self.jjBg2,ccp(420,60),getlocal("ac_cszx_buffStr"..self.othJjbg..(vo.buyed[self.othJjbg]>0 and "_yjs" or ""),{cfg.gemReduce*100})..(self.othJjbg == 1 and "%" or ""),G_getLS(20,16),370,{anchorCcp=ccp(0.5,0.5)})
    if vo.buyed[self.othJjbg]>0 then
        buffLb:setColor(G_ColorBlue)
    end
    local callFun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end
    
    self.tv = G_addTv(self.bgLayer,ccp(0,250),self.layerNum,CCSizeMake(G_SW,G_SH-650),callFun,callFun2,150,#cfg.taskList[self.curJjbg],{anchorCcp=ccp(0,0)})
    self:taskDw()

    local function refreshEventListener(event,data)
        print("刷新任务")
        if self.tv then
            self.tv:reloadData()
            self:taskDw()
        end
        self:changeJj(false)
    end
    self.eventListener = refreshEventListener
    eventDispatcher:addEventListener("cszx.refreshDqjd",refreshEventListener)
end

function acCszxTab2:tvHandler(cell,idx,cellH)
    local vo = acCszxVoApi:getAcVo()
    local cfg = acCszxVoApi:getCfg()
    local curTaskCfg = cfg.taskList[self.curJjbg][idx+1]

    local function getReward()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.cszx then
                acCszxVoApi:updateData(sData.data.cszx) 
                self.tv:reloadData()
                G_dadian2("ac_cszx_task"..self.curJjbg.."_"..(idx+1),1)
                vo = acCszxVoApi:getAcVo()
                eventDispatcher:dispatchEvent("cszx.refreshCjj",{cjj=vo.cjj})
            end
            if ret == true and sData.data.cszx.reward then
                --[{"formation":{"p1":2000}}]
                --[{"formation":{"p1":5000}},{"formation":{"p3":5}},{"cszx":{"cszx_p1":10}}]
                FormatItem2(sData.data.cszx.reward,false,true)
            end
        end
        if vo.buyed[self.curJjbg] == 1 then
            socketHelper:cszx_taskReward(self.curJjbg,idx+1,realSwitchSubTab)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_cszx_wgmjj"),28)
        end
    end
    local taskBtn = G_addBtn(cell,self.layerNum+1,ccp(G_SW/2,cellH/2),"","ac_cszx_taskBg"..self.curJjbg..".png","ac_cszx_taskBg"..self.curJjbg..".png",getReward,{anchorCcp=ccp(0.5,0.5)})

    local num1= 0
    local taskLimit = 1
    if vo and vo.taskList then
        num1 = vo.taskList[self.curJjbg][idx+1][1]--进度
    end
    local num2 = curTaskCfg.value--要求目标
    local rewardNum = math.min(math.floor(num1/num2),taskLimit)
    if num1 > num2 or (vo and vo.taskList and vo.taskList[self.curJjbg][idx+1][2] >= taskLimit) then
        num1 = num2
    end
    if num1 < 0 then
        num1 = 0
    end
    local params = {""}
    local taskStr = G_getTaskName(curTaskCfg.taskType,params)
    G_addWrapLb(cell, ccp(50,cellH/2+20), taskStr, G_getLS(20,16), 150, {anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(60,cellH/2-30),FormatNumber(num2),30,{anchorCcp=ccp(0,0.5)})

    local btnEnabled = false
    if vo and vo.taskList and vo.taskList[self.curJjbg][idx+1][2] >= taskLimit then
        G_addSp(cell,ccp(G_SW/2,cellH/2),"ac_cszx_hasGot.png",{anchorCcp=ccp(0.5,0.5),childNum=3})
        G_addLb(cell,ccp(G_SW/2,cellH/2),getlocal("activity_hadReward"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),childNum=4})
        btnEnabled = false
    elseif num1 >= num2 then
        btnEnabled = true
        local effSp = G_addOneEff(cell,ccp(G_SW/2,cellH/2),10,"ac_cszx_eff",{anchorCcp=ccp(0.5,0.5),startIdx=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        effSp:setScale(2)
    end

    local reward = FormatItem(curTaskCfg.r)
    local initX = 260
    local initY = cellH/2-10
    for k,v in pairs(reward) do
        local item = G_addItem(cell,self.layerNum+1,ccp(initX,initY),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true,childNum=2})
        initX = initX+90
    end

    taskBtn:setEnabled(btnEnabled)
end

function acCszxTab2:changeJj(change)
    local vo = acCszxVoApi:getAcVo()
    local cfg = acCszxVoApi:getCfg()
    if change == true then
        if self.curJjbg == 1 then
            self.curJjbg = 2
            self.othJjbg = 1
        else
            self.curJjbg = 1
            self.othJjbg = 2
        end
    end
    if self.jjBg1 == nil or self.jjBg2 == nil then
        return
    end

    self.jjBg1:removeAllChildrenWithCleanup(true)
    self.jjBg2:removeAllChildrenWithCleanup(true)

    self.jjBg1 = G_addScale9Sp(self.bgLayer,ccp(G_SW/2,G_SH-300),"ac_common_infoBkg2.png",CCRect(0,0,0,0),CCSizeMake(600,250),{anchorCcp=ccp(0.5,0.5)})
    self.jjBg2 = G_addScale9Sp(self.bgLayer,ccp(G_SW/2,150),"ac_common_infoBkg2.png",CCRect(0,0,0,0),CCSizeMake(600,250),{anchorCcp=ccp(0.5,0.5)})
    self.jjBg1:setOpacity(0)
    self.jjBg2:setOpacity(0)
    self.jjBg1:setTouchPriority(-(self.layerNum)*20-5)
    self.jjBg2:setTouchPriority(-(self.layerNum)*20-5)

    local jj1 = cfg.indexList[self.curJjbg]
    local jj2 = cfg.indexList[self.othJjbg]

    G_addSp(self.jjBg1,ccp(320,125),"ac_cszx_flag"..self.curJjbg..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(self.jjBg1,ccp(235,180),getlocal("ac_cszx_jjDesc"..self.curJjbg),G_getLS(20,16),380,{anchorCcp=ccp(0,0.5)})
    G_addSp(self.jjBg1,ccp(240,120),"ac_cszx_num_9.png",{anchorCcp=ccp(0,0.5)})
    G_addWrapLb(self.jjBg1,ccp(270,120),getlocal("ac_cszx_jjDesc3"),G_getLS(22,18),150,{anchorCcp=ccp(0,0.5)})
    
    local taskNum = #vo.taskList[self.curJjbg]
    local jdlb = G_addWrapLb(self.jjBg1,ccp(120,50),getlocal("ac_cszx_dqjd",{vo.taskList[self.curJjbg][taskNum][1]}),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5)})

    local buyFunc = function()
        local price = cfg.indexList[self.curJjbg].chargeSectionCN
        if G_isGermony() == true then
            price = cfg.indexList[self.curJjbg].chargeSectionDE
        end
        local parStr=(zgmatchCfg.cszx+price-1).."_"..self.curJjbg
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack()
                G_closeAllCommonDialog()
            end
            socketHelper:cszx_testCharge(parStr,callBack)
            ----- 直购测试接口 --------
        else
            G_gotoPay(price,parStr,self.layerNum)
            G_closeAllCommonDialog()
        end
    end
    local index = cfg.indexList[self.curJjbg].chargeSectionCN
    if G_isGermony() == true then
        index = cfg.indexList[self.curJjbg].chargeSectionDE
    end
    local moneyNum,mType = G_getMoneyName(index)
    local buyBtn,buyBtnMenu,buyBtnStr = G_addBtn(self.jjBg1,self.layerNum+2,ccp(500,120),getlocal("ac_dybjj_lb1",{moneyNum,mType}),"newUI_btn1.png","newUI_btn1.png",buyFunc,{anchorCcp=ccp(0.5,0.5)})
    if vo and vo.buyed and vo.buyed[self.curJjbg] == 1 then
        buyBtnStr:setString(getlocal("ac_cszx_yjs"))
        buyBtn:setEnabled(false)
    end

    local buffLb = G_addWrapLb(self.jjBg1,ccp(420,60),getlocal("ac_cszx_buffStr"..self.curJjbg..(vo.buyed[self.curJjbg]>0 and "_yjs" or ""),{cfg.gemReduce*100})..(self.curJjbg == 1 and "%" or ""),G_getLS(20,16),370,{anchorCcp=ccp(0.5,0.5)})
    if vo.buyed[self.curJjbg]>0 then
        buffLb:setColor(G_ColorBlue)
    end
    local changeFun = function()
        self:changeJj(true)
    end
    -- G_addSp(self.jjBg2,ccp(150,125),"ac_cszx_flag"..self.othJjbg..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addBtn(self.jjBg2,self.layerNum+2,ccp(320,125),"","ac_cszx_flag"..self.othJjbg..".png","ac_cszx_flag"..self.othJjbg..".png",changeFun,{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(self.jjBg2,ccp(235,180),getlocal("ac_cszx_jjDesc"..self.othJjbg),G_getLS(20,16),380,{anchorCcp=ccp(0,0.5)})
    G_addSp(self.jjBg2,ccp(240,120),"ac_cszx_num_9.png",{anchorCcp=ccp(0,0.5)})
    G_addWrapLb(self.jjBg2,ccp(270,120),getlocal("ac_cszx_jjDesc3"),G_getLS(22,18),150,{anchorCcp=ccp(0,0.5)})
    
    local taskNum = #vo.taskList[self.othJjbg]
    local jdlb = G_addWrapLb(self.jjBg2,ccp(120,50),getlocal("ac_cszx_dqjd",{vo.taskList[self.othJjbg][taskNum][1]}),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5)})

    local buyFunc = function()
        local price = cfg.indexList[self.othJjbg].chargeSectionCN
        if G_isGermony() == true then
            price = cfg.indexList[self.othJjbg].chargeSectionDE
        end
        local parStr=(zgmatchCfg.cszx+price-1).."_"..self.othJjbg
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack()
                G_closeAllCommonDialog()
            end
            socketHelper:cszx_testCharge(parStr,callBack)
            ----- 直购测试接口 --------
        else
            G_gotoPay(price,parStr,self.layerNum)
            G_closeAllCommonDialog()
        end
    end
    local index = cfg.indexList[self.othJjbg].chargeSectionCN
    if G_isGermony() == true then
        index = cfg.indexList[self.othJjbg].chargeSectionDE
    end
    local moneyNum,mType = G_getMoneyName(index)
    local buyBtn,buyBtnMenu,buyBtnStr = G_addBtn(self.jjBg2,self.layerNum+2,ccp(500,120),getlocal("ac_dybjj_lb1",{moneyNum,mType}),"newUI_btn1.png","newUI_btn1.png",buyFunc,{anchorCcp=ccp(0.5,0.5)})
    if vo and vo.buyed and vo.buyed[self.othJjbg] == 1 then
        buyBtnStr:setString(getlocal("ac_cszx_yjs"))
        buyBtn:setEnabled(false)
    end

    local buffLb = G_addWrapLb(self.jjBg2,ccp(420,60),getlocal("ac_cszx_buffStr"..self.othJjbg..(vo.buyed[self.othJjbg]>0 and "_yjs" or ""),{cfg.gemReduce*100})..(self.othJjbg == 1 and "%" or ""),G_getLS(20,16),370,{anchorCcp=ccp(0.5,0.5)})
    if vo.buyed[self.othJjbg]>0 then
        buffLb:setColor(G_ColorBlue)
    end
    self.tv:reloadData()
    self:taskDw()
end

function acCszxTab2:taskDw()
    local vo = acCszxVoApi:getAcVo()
    local cfg = acCszxVoApi:getCfg()
    local showLines = math.floor((G_SH-650)/150)
    local target = 1
    for idx=1,#vo.taskList[self.curJjbg],1 do
        local num1= 0
        local curTaskCfg = cfg.taskList[self.curJjbg][idx]
        if vo and vo.taskList then
            num1 = vo.taskList[self.curJjbg][idx][1]--进度
        end
        local num2 = curTaskCfg.value--要求目标
        if num1 < 0 then
            num1 = 0
        end
        if vo.taskList[self.curJjbg][idx][2] >= 1 then
        elseif num1 >= num2 then
            target = idx
        end
    end

    self.overFlowLines = math.max(target-showLines,0)
    self.tv:recoverToRecordPoint(CCPointMake(0,(G_SH-650-1200)+150*self.overFlowLines))
end

function acCszxTab2:dispose()
    eventDispatcher:removeEventListener("cszx.refreshDqjd",self.eventListener)
end