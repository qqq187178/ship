acJzzzTab1=commonDialog:new()

function acJzzzTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acJzzzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJzzzTab1:initTableView()
    self.jpgSp=G_addSp_noPlist(self.bgLayer, "public/ac_jzzz_bkg.jpg", ccp(G_SW*0.5,G_SH-G_is5x(100, 80)), {anchorCcp=ccp(0.5,1)})
    
    local sy=G_SH-220
    self.tvW=G_SW
    self.tvH=sy
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, 1)
end

function acJzzzTab1:tvHandler(cell,idx,cellH)
    local vo=acJzzzVoApi:getAcVo()
    local cfg=vo.acCfg
    G_addSp_noPlist(cell, "public/allianceDomain/aD_contentBg.jpg", ccp(G_SW*0.5,0), {anchorCcp=ccp(0.5,0)})

    -- choujiang
    local addx=-25
    local addy=-92
    local posTb={ccp(140.5+addx, 593+addy), ccp(320.5+addx, 462+addy), ccp(498.5+addx, 593+addy)}
    local posTb2={ccp(140.5+addx, 593+addy-85), ccp(320.5+addx, 462+addy-95), ccp(498.5+addx, 593+addy-85)}
    local function reFun()
        self:updateUI()
    end
    local function clkFun(a,b,tag)
        local td = acJzzzRdDialog:new()
        td:init(self.layerNum+1,reFun,tag)
    end
    for i=1,3 do
        local scale=i==2 and 1 or 0.8
        G_addSp(self.jpgSp, posTb[i], "ac_jzzz_tb"..i..".png", {anchorCcp=ccp(0.5,0.5), tag=i, callFun=clkFun, layerNum=self.layerNum, scale=scale} )
        G_addWrapLb(self.jpgSp, ccp(posTb2[i].x-80, posTb2[i].y), getlocal("ac_jzzz_rd"..i), G_getLS(20,16), 160, {anchorCcp=ccp(0,0.5), lbType="center"})
    end

    -- log
    local btnSize=80
    local btnStr1=getlocal("ac_jzzz_lb7", {1})
    local btnStr2=getlocal("ac_jzzz_lb7", {10})
    if base.harmonyversion == 1 then
        btnStr1=getlocal("sh_ac_tzdh_designBtn",{1})
        btnStr2=getlocal("sh_ac_tzdh_designBtn",{10})
    end
    G_addHistoryBtn2(12, cell, self.layerNum+1, 20+btnSize*0.5, 430, {btnStr1, btnStr2}, "ac_ainlt_btn2.png", "", true)

    -- task
    local btnY=G_is5x(120,80)
    G_addWrapLb(cell, ccp(30, btnY+250), getlocal("ac_jzzz_lb17", {cfg.taskLimit}), G_getLS(20,16), G_SW-60, {anchorCcp=ccp(0,0.5), lbType="center"})
    local taskIdx=vo.ti
    local taskCfg=cfg.taskRewardList[taskIdx]
    local taskBkg=G_addScale9Sp(cell, ccp(G_SW*0.5, btnY+G_is5x(100,90)), "ac_jzzz_bkg4.png", CCRect(185, 52, 1, 1), CCSizeMake(G_SW-30, 135), {anchorCcp=ccp(0.5,0)} )
    local tw=G_getW(taskBkg)
    local th=G_getH(taskBkg)
    G_addLb(taskBkg, ccp(tw*0.5, th-2), getlocal("ac_jzzz_lb4",{vo.tt, cfg.taskLimit}), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})
    local curNum=FormatNumber(math.min(vo.p,taskCfg.value1))
    local maxNum=FormatNumber(taskCfg.value1)
    G_addWrapLb(taskBkg, ccp(10, th*0.4), G_getTaskName(taskCfg.type, {curNum,maxNum}), G_getLS(20,16), tw-120, {anchorCcp=ccp(0,0.5)})
    
    local taskBtn=nil
    if vo.p<taskCfg.value1 then
        local function gotoFun()
            print("gotoFun")
            G_goToDialog(taskCfg.type, self.layerNum+1, true)
        end
        taskBtn=G_addBtn(taskBkg, self.layerNum+1, ccp(tw-10, th*0.4), getlocal("activity_heartOfIron_goto"), "ac_common_btn5.png", "ac_common_btn6.png", gotoFun, {anchorCcp=ccp(1,0.5)})
    else
        local function drawFun()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jzzz then
                    acJzzzVoApi:updateData(sData.data.jzzz)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jzzz_lb5"),30)
                    self:updateUI()
                    G_dadian2("acJzzz_task")
                end
            end
            socketHelper:jzzz_finish(realSwitchSubTab)
        end
        taskBtn=G_addBtn(taskBkg, self.layerNum+1, ccp(tw-10, th*0.4), getlocal("daily_scene_get"), "ac_common_btn7.png", "ac_common_btn8.png", drawFun, {anchorCcp=ccp(1,0.5)})
    end

    local function autoFun()
        print("autoFun")
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jzzz then
                acJzzzVoApi:updateData(sData.data.jzzz) 
                local diffGems = playerVoApi:getGems()-taskCfg.cost
                playerVoApi:setValue("gems",diffGems)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jzzz_lb5"),30)
                self:updateUI()
                G_dadian2("acJzzz_auto")
            end
        end
        local function callFun()
            socketHelper:jzzz_finish(realSwitchSubTab)
        end
        G_checkGem(taskCfg.cost,getlocal("ac_jzzz_lb22",{taskCfg.cost}),self.layerNum+1,callFun)
    end
    local autoBtn=G_addBtn(cell, self.layerNum+1, ccp(G_SW*0.3, btnY), getlocal("ac_jzzz_lb2"), "ac_common_btn17.png", "ac_common_btn18.png", autoFun, {anchorCcp=ccp(0.5,0)})
    G_addSp(cell, ccp(G_SW*0.3-10, btnY+68), "IconGold.png", {anchorCcp=ccp(1,0.5)})
    G_addLb(cell, ccp(G_SW*0.3-10, btnY+68), taskCfg.cost, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    local function refreshFun()
        print("refreshFun")
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jzzz then
                acJzzzVoApi:updateData(sData.data.jzzz) 
                local diffGems = playerVoApi:getGems()-cfg.refreshTaskCost
                playerVoApi:setValue("gems",diffGems)
                -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jzzz_lb5"),30)
                G_dadian2("acJzzz_refresh")
                self:updateUI()
            end
        end
        local function callFun()
            socketHelper:jzzz_newtask(realSwitchSubTab)
        end
        G_checkGem(cfg.refreshTaskCost,getlocal("ac_jzzz_lb23",{cfg.refreshTaskCost}),self.layerNum+1,callFun)
    end
    local refreshBtn=G_addBtn(cell, self.layerNum+1, ccp(G_SW*0.7, btnY), getlocal("ac_jzzz_lb3"), "ac_common_btn15.png", "ac_common_btn16.png", refreshFun, {anchorCcp=ccp(0.5,0)})
    G_addSp(cell, ccp(G_SW*0.7-10, btnY+68), "IconGold.png", {anchorCcp=ccp(1,0.5)})
    G_addLb(cell, ccp(G_SW*0.7-10, btnY+68), cfg.refreshTaskCost, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    if vo.tt>=cfg.taskLimit then
        taskBtn:setEnabled(false)
        autoBtn:setEnabled(false)
        refreshBtn:setEnabled(false)
    end
    -- buyBtn
    
    if vo.c~=1 then
        local moneyNum=G_getMoney_ac(cfg.needCharge)
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType=payCfg.moneyType[GetMoneyName()]
        local costStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
        G_addLb(cell, ccp(G_SW*0.5, G_is5x(20, 65)), costStr, 20, {anchorCcp=ccp(0.5,0)})
        local function buyFun()
            local td = acJzzzLvRdDialog:new()
            td:init(self.layerNum+2,reFun)
        end
        G_addBtn(cell, self.layerNum+1, ccp(G_SW*0.5, G_is5x(20, 5)), getlocal("ac_jzzz_lb1"), "ac_common_btn3.png", "ac_common_btn4.png", buyFun, {anchorCcp=ccp(0.5,0)})
    end
end

function acJzzzTab1:updateUI()
    local vo = acJzzzVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acJzzzTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
