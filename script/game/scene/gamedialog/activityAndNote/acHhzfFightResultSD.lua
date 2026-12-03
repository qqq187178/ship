-- 结算面板
acHhzfFightResultSD = smallDialog:new()

function acHhzfFightResultSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogLayer = nil
    self.allTabs = {}

    return nc
end

function acHhzfFightResultSD:dispose()
    self = nil
end

function acHhzfFightResultSD:init(layerNum, ranks, callBack_goto)
    local vo = acHhzfVoApi:getAcVo()
    self.logTb = acHhzfVoApi:checkLogData(ranks)
    self.layerNum = layerNum
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    self.dialogLayer:setPosition(ccp(0, 0))
    sceneGame:addChild(self.dialogLayer, layerNum)

    -- 背景遮罩
    local function touchLuaSpr()
        -- self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)

    local info1 = self.logTb[#self.logTb-1]
    local info2 = self.logTb[#self.logTb]

    if info1==nil or info2==nil then
        self:close()
        callBack_goto()
        print("error_achhzffightResultSD")
        return
    end

    local getResNum = 0
    local timeNum = 0
    local resRankNum = -1
    local timeRankNum = -1
    if info1.type==1 then
        getResNum = info1.myRank==-1 and vo.point or info1.myNum
        timeNum = info2.myRank==-1 and vo.wtime or info2.myNum
        resRankNum = info1.myRank
        timeRankNum = info2.myRank
    else
        getResNum = info2.myRank==-1 and vo.point or info2.myNum
        timeNum = info1.myRank==-1 and vo.wtime or info1.myNum
        resRankNum = info2.myRank
        timeRankNum = info1.myRank
    end
    getResNum = FormatNumber(getResNum)
    timeNum = GetTimeStrWithMinUnit(timeNum)

    local vo = acHhzfVoApi:getAcVo()
    self.bgLayer = G_addSp(self.dialogLayer, ccp(G_SW*0.5, G_SH*0.5), "ac_hhzf_fight_result_win.png", {anchorCcp=ccp(0.5,0.5)})
    self.thisW=G_getW(self.bgLayer)
    self.thisH=G_getH(self.bgLayer)

    local titleLb = G_addLb(self.bgLayer, ccp(self.thisW*0.5, self.thisH-220), getlocal("ac_hhzf_fight_result_title"), G_getLS(36,25), {anchorCcp=ccp(0.5, 0.5), isBold=true})
    local addStr = resRankNum>0 and "_win" or "_lose"
    local descLb1 = G_addWrapLb(self.bgLayer, ccp(5, self.thisH-313), getlocal("ac_hhzf_fight_result_desc1"..addStr, {getResNum,resRankNum}), G_getLS(22,18), self.thisW-10, {anchorCcp=ccp(0, 0.5), lbType="center"})
    local addStr = timeRankNum>0 and "_win" or "_lose"
    local descLb2 = G_addWrapLb(self.bgLayer, ccp(5, self.thisH-350), getlocal("ac_hhzf_fight_result_desc2"..addStr, {timeNum,timeRankNum}), G_getLS(22,18), self.thisW-10, {anchorCcp=ccp(0, 0.5), lbType="center"})
    -- local descLb3 = G_addWrapLb(self.bgLayer, ccp(5, 120), getlocal("ac_hhzf_fight_result_desc3", {shipWinNum,shipLoseNum}), G_getLS(22,18), self.thisW-10, {anchorCcp=ccp(0, 0.5), lbType="center"})

    local cfg = acHhzfVoApi:getCfg()
    local rdTb = {}
    if resRankNum>0 then
        for k,v in pairs(cfg.collectionRank) do
            if resRankNum>=v.t[1] and resRankNum<=v.t[2] then
                rdTb = FormatItem(v.r, true, true)
            end
        end
    end
    local rdTb2 = {}
    if timeRankNum>0 then
        for k,v in pairs(cfg.occupyRank) do
            if timeRankNum>=v.t[1] and timeRankNum<=v.t[2] then
                rdTb2 = FormatItem(v.r, true, true)
            end
        end
    end

    for i=#rdTb2,1,-1 do
        local isFind = false
        for k,v in pairs(rdTb) do
            if v.name == rdTb2[i].name then
                v.num = v.num + rdTb2[i].num
                isFind = true
            end
        end
        if isFind==false then
            table.insert(rdTb, rdTb2[i])
        end
    end

    local function eventHandler(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then     
            return #rdTb
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(90,80)
        elseif fn=="tableCellAtIndex" then
            local cell2=CCTableViewCell:new()
            cell2:autorelease()
            
            G_addItem(cell2, self.layerNum, ccp(0,0), 80, rdTb[index+1], {anchorCcp=ccp(0,0), touchNum=3, isShowNum=true})
            return cell2
        elseif fn=="ccTouchBegan" then
            isTvMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isTvMoved=true
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local function callback( ... )
        return eventHandler(...)
    end
    if #rdTb>0 then
        local hd=LuaEventHandler:createHandler(callback)
        local rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(500,80),nil)
        if #rdTb<5 then
            rewardTv:setPosition(160,180)
        else
            rewardTv:setPosition(70,180)
            rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            rewardTv:setMaxDisToBottomOrTop(120)
        end
        self.bgLayer:addChild(rewardTv,2)
        G_addSp(self.bgLayer, ccp(G_SW*0.5, 110), "ac_hhzf_fight_result_lb_bkg.png", {anchorCcp=ccp(0.5,0.5)})
    else
        -- descLb1:setPositionY(self.thisH*0.5+G_getLS(20,30))
        -- descLb2:setPositionY(self.thisH*0.5+G_getLS(20,30))
    end
    
    local function drawFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                acHhzfVoApi:updateSpecialData(sData.data)
                FormatItem2(sData.data.reward, true, true)
                self:close()
                callBack_goto()
            end
        end
        socketHelper:seawar_rankreward(realSwitchSubTab)
    end
    local function quitFun()
        self:close()
        callBack_goto()
    end
    if resRankNum>0 or timeRankNum>0 then
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 120), getlocal("daily_scene_get"), "newUI_btn6.png", "newUI_btn6.png", drawFun, {anchorCcp=ccp(0.5,1), touchNum=3})
    else
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 120), getlocal("exit"), "newUI_btn5.png", "newUI_btn5.png", quitFun, {anchorCcp=ccp(0.5,1), touchNum=3})
    end

    self:show()
end




