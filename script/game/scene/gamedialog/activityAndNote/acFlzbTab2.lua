acFlzbTab2=commonDialog:new()

function acFlzbTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acFlzbTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acFlzbTab2:initTableView()
    local vo=acFlzbVoApi:getAcVo()
    self.tvW=G_SW
    self.cellH=160
    local taskNum=#vo.acCfg.taskList[vo.curWeek]
    self.tvH=60*2+self.cellH*taskNum+20
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,20), self.layerNum+2, CCSizeMake(self.tvW, G_SH-380-50), callFun, callFun2, self.tvH, 1)
end

function acFlzbTab2:tvHandler(cell,idx,cellH)
    local vo=acFlzbVoApi:getAcVo()
    local cfgTb=vo.acCfg.taskList[vo.curWeek]
    local sy=self.tvH
    local itemW=80

    local cellBkg = G_addSp(cell, ccp(0, sy), "newUI_titleBkg.png", {anchorCcp=ccp(0,1)} )
    G_addLb(cellBkg, ccp(G_getW(cellBkg)*0.5, G_getH(cellBkg)*0.5), getlocal("ac_flzb_lb2"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
    sy=sy-G_getH(cellBkg)-5

    local isFirst=false
    for k,v in pairs(cfgTb) do
        if v.duration==2 and isFirst==false then
            isFirst=true
            local cellBkg2 = G_addSp(cell, ccp(0, sy), "newUI_titleBkg1.png", {anchorCcp=ccp(0,1)} )
            G_addLb(cellBkg2, ccp(G_getW(cellBkg2)*0.5, G_getH(cellBkg2)*0.5), getlocal("ac_flzb_lb3"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
            sy=sy-G_getH(cellBkg2)-5
        end

        local cbkg = G_addScale9Sp(cell, ccp(10, sy), "bagItemBg2.png", CCRect(2, 2, 34, 34), CCSizeMake(G_SW-30, self.cellH), {anchorCcp=ccp(0,1)} )
        sy=sy-G_getH(cbkg)-5

        local titleBg = CCSprite:createWithSpriteFrameName("aczjdz_new_titleBg.png")
        titleBg:setPosition(0, G_getH(cbkg)-5)
        titleBg:setAnchorPoint(ccp(0, 1))
        cbkg:addChild(titleBg)

        local taskCfg=cfgTb[k]
        local curCount=vo.task[vo.curWeek][k][2]
        local maxCount=taskCfg.limit
        local maxNum=taskCfg.value
        local taskNameStr=G_getTaskName(taskCfg.type, {FormatNumber(taskCfg.value)}, nil, true)..getlocal("ac_allianceshare_lab11", {curCount, maxCount})
        G_addWrapLb(cbkg, ccp(12, G_getH(cbkg)-9), taskNameStr, G_getLS(20,16), G_SW-60, {anchorCcp=ccp(0,1)})

        
        local rdTb=FormatItem(taskCfg.r, true, true)
        for k,v in pairs(rdTb) do
            G_addItem(cbkg, self.layerNum, ccp(10+(itemW+2)*(k-1), 15), itemW, v, {anchorCcp=ccp(0,0), touchNum=2, isShowNum=true})
        end

        local rx=G_getW(cbkg)-100
        local ry=G_getH(cbkg)*0.4
        if curCount>=maxCount then
            G_addLb(cbkg, ccp(rx, ry), getlocal("activity_hadReward"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=2})
        else
            local function goFun()
                G_goToDialog(taskCfg.type, self.layerNum, true)
            end
            G_addBtn(cbkg, self.layerNum, ccp(rx, ry), getlocal("ac_zjzb_lb8"), "newUI_btn5.png", "newUI_btn5.png", goFun, {anchorCcp=ccp(0.5,0.5), touchNum=5})
        end
    end
end

function acFlzbTab2:updateUI()
    local vo = acFlzbVoApi:getAcVo()
    if vo and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        -- recordPoint.y=0
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acFlzbTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
