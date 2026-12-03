acHhzfLogSD = smallDialog:new()

function acHhzfLogSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=560
    self.thisH=760
    return nc
end

function acHhzfLogSD:dispose()
    for k,v in pairs(self.allTabs) do
        self.allTabs[k]=nil
    end
    self.allTabs=nil
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer=nil
    end
    self = nil
end

function acHhzfLogSD:checkData(logTb)
    local tb = acHhzfVoApi:checkLogData(logTb)
    table.sort(tb, function(a,b)
        if a.roomTime>b.roomTime then
            return true
        elseif a.roomTime==b.roomTime and a.type>b.type  then
            return true
        end
    end)
    return tb
end

function acHhzfLogSD:init(layerNum, logTb)
    self.logTb = self:checkData(logTb)
    self.layerNum = layerNum
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    dialogBg:addChild(closeBtn)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_hhzf_btn_lb_log"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    self.tvH = self.thisH-50-68
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, self.thisH-50-68),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,68))
    self.bgLayer:addChild(self.tv,5)

    -- local topBkg = G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-60), "ac_hhzf_content_bkg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.thisW-20, 35), {anchorCcp=ccp(0.5,1), childNum=1})
    -- G_addLb(topBkg, ccp(50, G_getH(topBkg)*0.5), getlocal("alliance_scene_rank"), 20, {anchorCcp=ccp(0.5, 0.5)}) 
    -- G_addLb(topBkg, ccp(250, G_getH(topBkg)*0.5), getlocal("ac_hhzf_fight_rank_lb1"), 20, {anchorCcp=ccp(0.5, 0.5)}) 
    -- G_addLb(topBkg, ccp(420, G_getH(topBkg)*0.5), getlocal("ac_hhzf_fight_rank_lb6"), 20, {anchorCcp=ccp(0.5, 0.5)}) 

    G_addWrapLb(self.bgLayer, ccp(self.thisW*0.5, 38), getlocal("ac_hhzf_mian_rank_tips"), 20, self.thisW-10, {anchorCcp=ccp(0.5, 0.5), lbType="center",fColor = G_ColorEquipOrange})
end

function acHhzfLogSD:getCellH(idx)
    local ch = 126
    if self.curIdx==idx+1 then
        local len = #self.logTb[idx+1].list
        ch = 126 + 35 + 91*len
    end
    return ch
end

function acHhzfLogSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.logTb
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW, self:getCellH(idx))
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acHhzfVoApi:getAcVo()
        local cfg = acHhzfVoApi:getCfg()

        local v = self.logTb[idx+1]
        local timeStr = G_getDataTimeStr(v.roomTime)
        local nameStr = getlocal("ac_hhzf_fight_rank_name", {v.roomId})
        local rankNum = v.myRank==-1 and getlocal("dimensionalWar_out_of_rank") or v.myRank
        local myNum = v.type==1 and getlocal("ac_hhzf_fight_rank_lb5", {v.myNum}) or getlocal("ac_hhzf_fight_rank_lb3", {G_formatActiveDate(v.myNum)})
        local hasReward = v.myRank>0
        local canDraw = #self.logTb-idx>tonumber(vo.r or 0)*2

        local function drawFun()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    acHhzfVoApi:updateSpecialData(sData.data)
                    FormatItem2(sData.data.reward, true, true)
                    self:updateUI()
                end
            end
            socketHelper:seawar_rankreward(realSwitchSubTab)
        end
        local ch = self:getCellH(idx)
        local btnX = self.thisW-145
        local btnY = 40
        local bkgSp = G_addSp(cell, ccp(self.thisW*0.5, ch), "ac_hhzf_join_log_cell_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
        local timeLb = G_addLb(bkgSp, ccp(10, G_getH(bkgSp)-18), timeStr, G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
        local ly = 40
        local nameLb = G_addWrapLb(bkgSp, ccp(10, ly), nameStr, G_getLS(20,18), 120, {anchorCcp=ccp(0, 0.5), lbType="left"})
        local rankLb = G_addWrapLb(bkgSp, ccp(135, ly+15), getlocal("ac_hhzf_fight_rank_lb4", {rankNum}), G_getLS(20,18), 220, {anchorCcp=ccp(0, 0.5), lbType="center"})
        local numLb = G_addWrapLb(bkgSp, ccp(135, ly-15), myNum, G_getLS(20,18), 220, {anchorCcp=ccp(0, 0.5), lbType="center", fColor=G_ColorEquipBlue})
        local lbW = 120
        if hasReward == false then
            G_addWrapLb(bkgSp, ccp(btnX-lbW*0.5, btnY), getlocal("ac_hhzf_fight_rank_no_reward"), G_getLS(20,18), lbW, {anchorCcp=ccp(0, 0.5), fColor=G_ColorGray2, lbType="center"})
        elseif canDraw== false then
            G_addWrapLb(bkgSp, ccp(btnX-lbW*0.5, btnY), getlocal("activity_hadReward"), G_getLS(20,18), lbW, {anchorCcp=ccp(0, 0.5), fColor=G_ColorGreenNew, lbType="center"})
        else
            G_addBtn(bkgSp, self.layerNum, ccp(btnX, btnY), getlocal("daily_scene_get"), "newUI_btn6.png", "newUI_btn6.png", drawFun, {anchorCcp=ccp(0.5,0.5), childNum=4, touchNum=3, scale=0.8})
        end
        
        local function arrwoFun()
            local oldH = self:getTotalH()
            if self.curIdx==idx+1 then
                self.curIdx = nil
            else
                self.curIdx = idx+1
            end
            self:updateUI(oldH)
        end
        local arrowBtn = G_addBtn(bkgSp, self.layerNum, ccp(self.thisW-60, btnY), "", "ac_hhzf_join_log_arrow.png", "ac_hhzf_join_log_arrow.png", arrwoFun, {anchorCcp=ccp(0.5,0.5), childNum=4, touchNum=3, scale=0.8})

        arrowBtn:setRotation(90)
        if self.curIdx~=idx+1 then
            arrowBtn:setRotation(0)
            return cell
        end

        local sy = ch - 126
        local topBkg = G_addScale9Sp(cell, ccp(20, sy), "ac_hhzf_content_bkg.png", CCRect(10, 10, 1, 1), CCSizeMake(520, 35), {anchorCcp=ccp(0,1), childNum=1})
        if #v.list<1 then
            G_addLb(topBkg, G_getC(topBkg), getlocal("ac_hhzf_fight_rank_no_rank"), 20, {anchorCcp=ccp(0.5, 0.5)}) 
            return cell
        end
        G_addLb(topBkg, ccp(80, G_getH(topBkg)*0.5), getlocal("alliance_scene_rank"), 20, {anchorCcp=ccp(0.5, 0.5)}) 
        G_addLb(topBkg, ccp(268, G_getH(topBkg)*0.5), getlocal("ac_hhzf_fight_rank_lb1"), 20, {anchorCcp=ccp(0.5, 0.5)}) 
        G_addLb(topBkg, ccp(430, G_getH(topBkg)*0.5), v.type==1 and getlocal("ac_hhzf_fight_rank_lb6") or getlocal("ac_hhzf_fight_rank_lb2"), 20, {anchorCcp=ccp(0.5, 0.5)}) 

        sy = sy - 35
        local tb=v.list
        for k2,v2 in pairs(tb) do
            local rIdx = k2
            local info = v2
            local rankbgstr = "ac_hhzf_rank_bkg_small_"..rIdx..".png"
            local rankIconStr = "common_rank"..rIdx.."Icon.png"
            if rIdx > 3 then
                rankbgstr = "ac_hhzf_rank_bkg_small_4.png"
                rankIconStr = "common_rank4Icon.png"
            end
            local backBg = G_addSp(cell, ccp(20, sy), rankbgstr, {anchorCcp=ccp(0, 1)})
            local bh = G_getH(backBg)
            local ranksmall = G_addSp(backBg, ccp(5, bh*0.5), rankIconStr, {anchorCcp=ccp(0, 0.5)})
            if rIdx>3 then
                ranksmall:setPositionX(15)
                G_addLb(ranksmall, ccp(G_getW(ranksmall)*0.5, G_getH(ranksmall)*0.5 - 4), rIdx, 24, {anchorCcp=ccp(0.5, 0.5)})
            end

            local params = {}
            params.posX = 90
            params.posY = bh*0.5+30
            params.headWidth = 60
            params.parent = backBg
            params.pic = info[4] or ""
            params.add = info[5] or ""
            params.border = info[6] or ""
            local photoBgSp = G_addPhotoCommon(params)

            G_addLb(backBg, ccp(268, bh*0.5), "S"..info[1].." "..info[3], 20, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorEquipBlue})
            G_addLb(backBg, ccp(430, bh*0.5), v.type==1 and info[7] or G_formatActiveDate(info[7]), 20, {anchorCcp=ccp(0.5, 0.5)})
            sy = sy-91
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acHhzfLogSD:getTotalH()
    local th = 0
    for k,v in pairs(self.logTb) do
        th = th + self:getCellH(k-1)
    end
    return th
end

function acHhzfLogSD:updateUI(oldH)
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        local newH = self:getTotalH()
        if oldH==nil then
            self.tv:recoverToRecordPoint(recordPoint)
        elseif newH>self.tvH then
            recordPoint.y = math.min(recordPoint.y + oldH-newH, 0)
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end
